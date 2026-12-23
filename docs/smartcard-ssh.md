# SSH Access with a PIV Smartcard

This page describes how to authenticate to homelab hosts with the PIV
authentication key on a smartcard instead of a file-based private key.

## Prerequisites

- A PIV card or YubiKey with a certificate and private key in slot 9A
  (PIV Authentication).
- OpenSC installed on the client. On Debian and Ubuntu:

  ```sh
  sudo apt install opensc
  ```

- The `pcscd` service running on the client.

## Client configuration

The recommended approach is to load the card key into the SSH agent once per
login session. This avoids a PIN prompt on every connection.

Load the card into the SSH agent:

```sh
ssh-add -s /usr/lib/x86_64-linux-gnu/opensc-pkcs11.so
ssh-add -l   # the card key shows as "PIV AUTH pubkey"
```

On GNOME, the SSH agent is `gcr-ssh-agent` with
`SSH_AUTH_SOCK=/run/user/<uid>/gcr/ssh`.

Then use a simple host entry in `~/.ssh/config`:

```sshconfig
Host godel
    HostName godel.example.lan
    User efortmeyer
    # Reuse one authenticated connection
    ControlMaster auto
    ControlPath ~/.ssh/cm-%C
    ControlPersist 10m
```

When the agent holds the card key, SSH uses it for every connection without a
PIN prompt.

### Without an agent

If you do not use an SSH agent, add `PKCS11Provider` to each host entry:

```sshconfig
Host godel
    HostName godel.example.lan
    PKCS11Provider /usr/lib/x86_64-linux-gnu/opensc-pkcs11.so
```

SSH opens the card itself on every connection and prompts for the PIN. The
path above is for Debian and Ubuntu on x86_64. To find the library on
other systems:

```sh
dpkg -L opensc-pkcs11 | grep opensc-pkcs11.so   # Debian/Ubuntu
```

**Do not combine both.** When the agent already holds the card key, a
`PKCS11Provider` line still makes SSH open the card and prompt
`Enter PIN for '<token label>':`. The token label is often the user's name,
so the prompt can look like a passphrase request for a key file that does
not exist.

## Exporting the public key

To get the public key from the card in OpenSSH format:

```sh
ssh-keygen -D /usr/lib/x86_64-linux-gnu/opensc-pkcs11.so
```

Copy the output line into the host's `authorized_keys` file in the repo.

## Server configuration

On Gödel, the key lives in:

```
nixos/hosts/godel/authorized_keys
```

Append the PIV public key, commit it, and rebuild the host as described in
the Quick Start.

## Unattended connections

Services that use SSH with `BatchMode=yes` (for example, the Docker socket
tunnel described in [Docker Architecture](./docker-architecture.md)) cannot
prompt for a PIN and cannot interact with the user. They only connect while
the card key is in the SSH agent. After a reboot, they fail until
`ssh-add -s` runs again.

Give such services a retry backoff so they do not fill the server's auth log
with failed logins. Pass `-S none` so they do not join a `ControlMaster`
connection:

```sh
ssh -S none -o BatchMode=yes godel true
```

With `ControlPersist`, an authenticated master connection stays usable for up
to that long after the card is removed. Close it early if needed:

```sh
ssh -O exit godel
```

## Verification

```sh
ssh -v godel
```

Look for these lines in the verbose output:

- `Offering public key: PIV AUTH pubkey RSA SHA256:... agent` (the agent
  holds the key)
- `Server accepts key`

Then confirm you get a shell without a password prompt.

To verify the connection without joining an existing `ControlMaster` connection:

```sh
ssh -v -S none godel true
```

## Troubleshooting

- **Card not detected:** confirm `pcscd` is running and the reader shows up
  in `pkcs15-tool --list-certificates`.
- **PIN prompts on every connection:** the host entry has `PKCS11Provider`,
  so SSH opens the card itself. Load the key into the agent and remove the
  line. To confirm, `ssh -S none -o PKCS11Provider=none godel true` should
  connect without a prompt.
- **Prompt for a key you do not have:** a prompt naming your token label
  (for example `Enter PIN for 'efortmeyer':`) comes from `PKCS11Provider`,
  not from a key file; see the bullet above.
- **Lockout risk:** keep at least one other working key in `authorized_keys`
  until smartcard login has been confirmed on every host, and make sure you
  can still reach initrd unlock if the card is unavailable.
