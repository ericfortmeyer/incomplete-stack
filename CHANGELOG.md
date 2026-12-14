## 0.22.0 (2026-12-13)

### Feat

- **initramfs**: add TPM2 unlock fallback after PIV

### Fix

- **initramfs**: correct pkcs11 hook filename typo

## 0.21.0 (2026-11-28)

### Feat

- **smartcard**: add PIV-backed RSA-OAEP encrypt and decrypt scripts

### Fix

- **polkit**: allow snapd manage for active local user as workaround for pam_pkcs11 failure
- **initramfs**: limit filter to files only
- **hiram**: restore smartcard PAM auth on Ubuntu 26.04

## 0.20.2 (2026-11-27)

### Fix

- **godel**: accept piv smartcard ssh key

## 0.20.1 (2026-11-26)

### Fix

- **smartcard**: rename sudo pam alternative to pam-sudo

## 0.20.0 (2026-11-14)

### Feat

- **polkit**: add drop files

## 0.19.0 (2026-09-17)

### Feat

- **pam.d**: add polkit smartcard alternative

### Refactor

- **initramfs-tools**: consolidate and enhance pcscd startup for LUKS unlock

## 0.18.0 (2026-08-19)

### Feat

- **smartcard**: enable PIV smartcard unlock for LUKS and GDM login

## 0.17.0 (2026-08-17)

### Feat

- **pam_pkcs11**: refactor smartcard auth with CN-to-login mapping

## 0.16.0 (2026-08-13)

### Feat

- **initramfs**: add smartcard-backed LUKS unlock support

### Fix

- **initramfs**: remove askpass from cryptsetup open script

## 0.15.0 (2026-08-12)

### Feat

- **initramfs-tools**: add boot hooks and scripts

## 0.14.0 (2026-07-18)

### Feat

- **godel**: add docker architecture documentation

## 0.13.0 (2026-07-06)

### Feat

- **godel**: add aggressive build/image retention + repo mirroring

### Fix

- **godel**: correct build gc configuration

## 0.12.0 (2026-07-04)

### Feat

- **godel**: store build cache and images on hard disk, configure build cache size + age

## 0.11.2 (2026-07-03)

### Refactor

- **godel**: use port 5443 for tls connections (#33)

## 0.11.1 (2026-07-03)

### Refactor

- **godel**: use environment options for aliases and env variables (#32)

## 0.11.0 (2026-07-02)

### Feat

- **godel**: install custom tool dependencies (#31)

## 0.10.0 (2026-07-02)

### Feat

- **godel**: add ssh access (#30)

## 0.9.0 (2026-07-01)

### Feat

- **godel**: add private docker registry (#29)

### Refactor

- **godel**: move each service into its own file (#28)

## 0.8.0 (2026-06-30)

### Feat

- **godel**: mount cold storage

### Fix

- **godel**: use luks key path available to initrd (#27)
- **godel**: add nameservers

### Refactor

- **godel**: modularize host config

## 0.7.0 (2026-06-28)

### Feat

- **godel**: upgrade nixos to 26.05 (#23)

## 0.6.2 (2026-06-28)

### Fix

- **godel**: use correct configuration file syntax
- **godel**: correct configuration file syntax errors

## 0.6.1 (2026-06-28)

### Fix

- **godel**: correct import of filesystems module

### Refactor

- **godel**: simplify module structure

## 0.6.0 (2026-02-15)

### Feat

- **godel**: enable autosuggestions and syntax highlighting in zsh

### Fix

- **godel**: use correct name for knob

## 0.5.0 (2026-02-15)

### Feat

- add vscode profiles

## 0.4.0 (2026-02-15)

### Feat

- **godel**: add p10k λ-minimal preset and Nix toggle for richer variant
- **godel**: add homelab learning packages
- **godel**: remove desktop GUI
- **godel**: make BIOS boot by-id, modularize host, and declare user+SSH
- **godel**: introduce initial NixOS host configuration and modular base system

### Fix

- **godel**: use correct dollar sign escaping
- **godel**: import the new p10k module
- **godel**: remove packages missing from nixos
- **godel**: use psysh
- **godel**: use phpstan package
- **godel**: use openresolv instead of resolveconf
- **godel**: remove non-existent plugin knob
- **godel**: let nix manage omz stuff, gosh
- **godel**: remove explicit usage of powerlevel10k theme
- **godel**: add static ip reservation
- **godel**: prevent missing plugin warning
- **godel**: make initrd ssh hostname explicit
- **godel**: add powerlevel10k package
- **godel**: use power level 10k if present
- **godel**: apply zshrc tweaks
- **godel**: use sh in initrd shell environment
- **godel**: use multi.user target
- **godel**: correct module import spelling
- **godel**: add packages module
- **godel**: add shell flair
- **godel**: keep ssh sessions alive
- **godel**: make MOTD appear
- **godel**: correct display and desktop manager configurations
- **godel**: add Gödel-number MOTD + tidy section comments + tg3/PHY ordering
- **godel**: ensure broadcom module is loaded in stage 2
- **godel**: make tg3 work in initrd
- **godel**: use correct nic driver to enable initrd ssh
- **godel**: remove unsupported kernel modules
- **godel**: add nic drivers to initrd
- **godel**: prevent module source clash
- **godel**: remove duplicate initrd enable configuration
- **godel**: enable initrd SSH unlock
- **godel**: switch to uuid and partuuid disk references
- **godel**: add flake.lock to version control system
- **godel**: add authorized key for manna
- **godel**: add hardware configuration to flake
- **godel**: deduplicate module imports, add project root argument
- **godel**: configure system state, include git
- **godel**: enable network manager
- **godel**: make users.nix corrections
- **godel**: correct networking configurations

## 0.3.5 (2026-02-11)

### Fix

- **hiram**: correct vscode ext file name

## 0.3.4 (2026-02-11)

### Fix

- **hiram**: remove dbeaver
- **hiram**: use pruned package list
- **hiram**: remove missing packages
- **hiram**: use php.list, use docker stable

## 0.3.3 (2026-02-11)

### Fix

- **hiram**: use slack jessie, correct keyring perms

## 0.3.2 (2026-02-10)

### Fix

- **hiram**: add missing directory to file iteration

## 0.3.1 (2026-02-10)

### Fix

- **hiram**: correct filename expansion

## 0.3.0 (2026-02-10)

### Feat

- **hiram**: use nvm v0.40.4

## 0.2.0 (2026-02-10)

### Feat

- **hiram**: use node lts

### Fix

- **hiram**: add missing sources files

## 0.1.1 (2026-02-10)

### Fix

- **hiram**: remove missing script

## 0.1.0 (2026-02-02)

### Feat

- **gödel**: add init configuration files
- **hiram**: add bootstrapping scripts
- add settings and assets
- add folder scaffolding and docs
- initial commit
