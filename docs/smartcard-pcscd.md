# Smartcard authentication with pcscd on hiram (Ubuntu 26.04)

## Summary

PAM smartcard login on hiram stopped working after upgrading to Ubuntu 26.04. AppArmor denied `pcscd` reads of `/proc/<pid>/fdinfo`, and the daemon's D-Bus access to PolicyKit was not permitted. This document records the fix and how to verify, maintain, and roll it back.

## Symptoms

- Smartcard PAM authentication fails or hangs.
- The kernel log contains `apparmor="DENIED"` entries for `pcscd` on `/proc/<pid>/fdinfo/` reads.
- `pcscd` was started with `--disable-polkit`, so PolicyKit was not consulted.

Reproduce with:

```bash
sudo journalctl --identifier -k | grep -i 'apparmor="DENIED".*pcscd'
```

## Root cause

- **fdinfo reads:** The packaged `pcscd` AppArmor profile does not allow reading `/proc/<pid>/fdinfo`. Ubuntu 26.04 enforces this path, and the denials block card access.
- **PolicyKit:** The `--disable-polkit` flag was a workaround. Without polkit, smartcard access checks did not behave correctly for PAM login.

## Fix

### 1. AppArmor local override

File: `hosts/hiram/apparmor/usr.sbin.pcscd`
Installed to: `/etc/apparmor.d/local/usr.sbin.pcscd`

```apparmor
# Allow pcscd to read fdinfo of processes it inspects.
@{PROC}/@{pid}/fdinfo/ r,
@{PROC}/@{pid}/fdinfo/* r,
```

The base profile at `/etc/apparmor.d/usr.sbin.pcscd` is unmodified and must include the local override:

```apparmor
include if exists <local/usr.sbin.pcscd>
```

Scope: `@{pid}` matches every numeric PID, so this grants read access to the fdinfo of all processes, not only pcscd's own. The `/proc/self/fdinfo/*` form was tested first and did not cover the denied access in this setup.

### 2. PolicyKit and D-Bus access

  dbus send
    bus=system
    interface="org.freedesktop.PolicyKit1.Authority"
    member="CheckAuthorization"
    peer=(label=unconfined),

## Deployment

```bash
sudo install -m 0644 hosts/hiram/apparmor/usr.sbin.pcscd /etc/apparmor.d/local/usr.sbin.pcscd
sudo apparmor_parser -Q /etc/apparmor.d/usr.sbin.pcscd
sudo apparmor_parser -r /etc/apparmor.d/usr.sbin.pcscd
sudo systemctl daemon-reload
sudo systemctl restart pcscd
```

## Verification

```bash
sudo aa-status | grep pcscd
sudo journalctl --identifier=kernel -k -f | grep -i 'apparmor="DENIED".*pcscd'
pcsc_scan
```

Then test PAM smartcard login in a fresh session. Confirm that no new DENIED lines appear during login.

## Maintenance

- After every `apparmor` or `pcscd` update, check that the base profile still includes the local file. Package upgrades can replace the base profile.
- Reapply the deployment steps after upgrades if the local file is missing.
- Re-evaluate the `@{pid}` rule if the denials become specific to pcscd's own descriptors. Narrowing it reduces exposure.

## Rollback

```bash
sudo rm /etc/apparmor.d/local/usr.sbin.pcscd
sudo apparmor_parser -r /etc/apparmor.d/usr.sbin.pcscd
sudo systemctl restart pcscd
```

## Platform comparison

Debian Trixie and NixOS do not show this issue, so the change is specific to the Ubuntu 26.04 profile set.
