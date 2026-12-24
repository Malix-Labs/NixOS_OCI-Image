## [0.4.4] - 2026-12-24

### 🐛 Bug Fixes

- *(oci)* Use lowercase systemd-boot*.efi source path so BOOT*.EFI is copied into ESP

## [0.4.3] - 2026-12-24

### 🐛 Bug Fixes

- *(oci)* Bump ESP SizeMinBytes to 512M for FAT32 UEFI compatibility

### ⚙️ Miscellaneous Tasks

- *(template)* Sync <https://github.com/Malix-Labs/Template.git@release/malix> (b521bf2)

## [0.4.2] - 2026-12-24

### 🐛 Bug Fixes

- *(ci)* Attach UEFI_64 capability schema after OCI image import

### ⚙️ Miscellaneous Tasks

- *(ci)* Drop rumdl CHANGELOG.md exclude and format with upstream Template-Nix

## [0.4.1] - 2026-12-23

### 🐛 Bug Fixes

- *(ci)* Allow 2-space indent for .tf and exclude generated CHANGELOG.md from rumdl

## [0.4.0] - 2026-12-23

### 🚀 Features

- *(tofu)* Add reusable community-publisher module

## [0.3.2] - 2026-12-23

### 🐛 Bug Fixes

- *(ci)* Use publication-summary list-publications subcommand

## [0.3.1] - 2026-12-23

### 🐛 Bug Fixes

- *(ci)* Poll image import state instead of unsupported --wait-for-state

## [0.3.0] - 2026-12-23

### 🚀 Features

- *(ci)* Publish OCI Community Applications on release

## [0.2.1] - 2026-12-23

### 🐛 Bug Fixes

- *(ci)* Pass secrets: inherit to release workflow and fix changelog spacing

### 🚜 Refactor

- *(ci)* Delegate GitHub App release flow back to CIX

## [0.2.0] - 2026-12-23

### 🚀 Features

- *(ci)* Mint GitHub App token in release job to trigger deploy

### ⚙️ Miscellaneous Tasks

- *(ci)* Rename release asset prefix to nixos-oracle-cloud

## [0.1.0] - 2026-12-23

### 🚀 Features

- *(oci)* Scaffold NixOS OCI image flake and deploy workflow
- *(oci)* Switch to systemd-repart qcow2 and enable releases
- *(ci)* Enable userns and bump template-nix for changelog fix

### 🎨 Styling

- *(nix)* Fix deadnix unused arg and nixfmt formatting
