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

This rule removes an authentication requirement for snap management. Any process running as user 1000 in the active local session can install, remove, or refresh snaps without authenticating. This is an accepted risk on a single-user workstation, but it should be removed once the `pam_pkcs11` random-value failure is fixed. Snap changes can execute code with elevated privileges, so the rule should be reviewed if the account is shared or the workstation is used by others.

### Verification

Confirm the rule is loaded and the action succeeds without a prompt:

```bash
pkaction --action-id io.snapcraft.snapd.manage --verbose
snap refresh --list
```

If the rule is not applied, check that the file is in `/etc/polkit-1/rules.d/` with a `.rules` extension and that the file has valid JavaScript syntax. polkit reloads rules automatically.
