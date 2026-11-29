# Smartcard-Backed Secret Encryption

## Purpose

These scripts encrypt small secrets, such as passwords and recovery phrases, so that only the holder of a PIVKey C915 smartcard can decrypt them. The private key never leaves the card. Decryption happens on the card, and the plaintext is returned only to the local terminal session.

The scripts are used on the homelab workstations Samson (Ubuntu 26.04), Hiram (Debian Trixie), and Gödel (NixOS). The encryption side needs only the public key, which is read from the card. The decryption side needs the physical card, its PIN, and the reader.

## Workflow

- **Encrypt:** `piv-encrypt` reads the public key from the card's authentication slot (9A) using `ssh-keygen -D`, converts it to PEM, and encrypts the input with RSA-OAEP, SHA-256, MGF1-SHA-256, and an empty label. A named pipe passes the key to OpenSSL, so the public key is never written to disk.
- **Decrypt:** `piv-decrypt` asks the card to perform a raw RSA operation (`rsa_padding_mode:none`). The script then removes the OAEP padding in shell, checking the label hash and separator before releasing any plaintext.

## Benefits Over GPG

| Area | PIV via these scripts | GPG with a smartcard |
| --- | --- | --- |
| Background services | None beyond the PC/SC daemon | Requires `gpg-agent` and `scdaemon`, which can conflict with other card consumers |
| Key handling on disk | Public key is fetched from the card when needed | Public key is typically kept in the local keyring |
| Padding | RSA-OAEP with SHA-256 is explicit and verifiable | GPG's encryption format and its card interaction are harder to audit |
| Dependencies | OpenSSL, `pkcs11-provider`, OpenSC, and coreutils | GnuPG and its agent stack |
| Terminal workflow | One command per direction, with no session state | Agent state and PIN caching can cause surprises |
| Auditability | Two short POSIX scripts | Large codebase, with behavior spread across several components |

The main advantage is simplicity. The scripts depend on a small set of tools with well-defined roles, and every step is visible in the code.

## Limitations

- **Size:** RSA-OAEP with SHA-256 on a 2048-bit key limits plaintext to about 190 bytes. This is suitable for passwords and short secrets but not for files. GPG handles large data with a hybrid symmetric scheme.
- **Recipients:** The scripts support one key. GPG supports multiple recipients and subkeys.
- **Recovery:** Data is unrecoverable if the card is lost or damaged and no other copy exists. This risk has been accepted for this use case.
- **Key size:** The 9A key is 2048-bit. GitHub's 3072-bit requirement for signing keys applies to a separate key, which is planned for slot 9C.

*This document describes technical design and is not security certification. Review the scripts and their dependencies before relying on them for critical data.*
