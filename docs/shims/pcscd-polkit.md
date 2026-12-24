# Polkit Rule for Snap Management Under Smartcard Authentication Failure

## Problem

Software Updater and App Center could not perform snap management actions because smartcard authentication failed. The polkit agent helper invoked `pam_pkcs11` to authenticate the request, and the PAM module reported:

```text
polkit-agent-helper-1[5668]: pam_pkcs11(polkit-1:auth): get_random_value() failed: open() failed: Operation not permitted
```

The module needs random bytes to build its authentication challenge. The `open()` call was denied with `EPERM`, so the module could not start the smartcard exchange, and polkit refused the action.

### Cause

The denied `open()` indicates the polkit agent helper process lacks permission to read the random source that `pam_pkcs11` uses. The likely causes are a mandatory access control policy (such as AppArmor) or a restricted service context that blocks access to `/dev/urandom` for this process. The exact cause has not been confirmed. Checking the kernel audit log and the journal for AppArmor denials referencing `polkit-agent-helper-1` or `pam_pkcs11` will confirm which.

Until the root cause is fixed, the smartcard PAM path cannot complete for these requests.

### Upstream bug report

Bug report: [polkit-agent-helper sandbox breaks pam_pkcs11: get_random_value() open(/dev/urandom) EPERM](https://bugs.launchpad.net/ubuntu/+source/policykit-1/+bug/2193982)

The failure was reported upstream against polkit. The bug stops `polkit-agent-helper-1` from completing `pam_pkcs11` smartcard authentication, so any polkit action that needs authentication fails for a smartcard user. On this workstation that showed up as Software Updater and App Center being unable to install, remove or refresh snaps (`io.snapcraft.snapd.manage`), which is why the workaround rule below exists.

A lead for the root cause: the polkit-agent-helper(8) man page (https://man.archlinux.org/man/polkit-agent-helper.8.en) says newer polkit releases run the helper as a sandboxed, socket-activated systemd service, and that PAM modules which need more access must ship a systemd drop-in override for it. A sandbox that blocks the helper from opening the random source would produce the `open() failed: Operation not permitted` error above. This has not been confirmed on this machine.

Remove the workaround rule (`shared/polkit-1/rules.d/snap.rules`) once the bug is fixed and smartcard authentication works for polkit again.

### Workaround

The drop file below grants the `io.snapcraft.snapd.manage` action without a password prompt to two cases:

- The root user on a local session.
- User ID 1000, when the session is local and active.

```javascript
polkit.addRule(function(action, subject) {
    const allowedActions = [
        "io.snapcraft.snapd.manage",
    ];

    const allowedUids = [
        1000,
    ];

    if (allowedActions.indexOf(action.id) === -1)
        return undefined;

    if (subject.local && subject.user === "root")
        return polkit.Result.YES;

    if (subject.local && subject.active &&
        allowedUids.indexOf(subject.uid) !== -1) {
        return polkit.Result.YES;
    }
});
```

The rule is scoped to a single action identifier. Other polkit actions still use the normal authentication path. The `subject.active` check means the grant applies only when the user is at the console or in an active graphical session, not over an inactive session.

### Tradeoff

This rule removes an authentication requirement for snap management. Any process running as user 1000 in the active local session can install, remove, or refresh snaps without authenticating. This is an accepted risk on a single-user workstation, but it should be removed once the upstream bug (see [Upstream bug report](#upstream-bug-report)) is fixed. Snap changes can execute code with elevated privileges, so the rule should be reviewed if the account is shared or the workstation is used by others.

### Verification

Confirm the rule is loaded and the action succeeds without a prompt:

```bash
pkaction --action-id io.snapcraft.snapd.manage --verbose
snap refresh --list
```

If the rule is not applied, check that the file is in `/etc/polkit-1/rules.d/` with a `.rules` extension and that the file has valid JavaScript syntax. polkit reloads rules automatically.
