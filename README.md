<div align="center">

# 🥮 Baklava Linux

**A custom Arch Linux distribution with Hyprland, Quickshell, and the Catppuccin aesthetic.**

[![Build ISO](https://github.com/sonusid1325/baklava-arch/actions/workflows/build-iso.yml/badge.svg)](https://github.com/sonusid1325/baklava-arch/actions/workflows/build-iso.yml)
[![Release](https://github.com/sonusid1325/baklava-arch/releases)](https://github.com/sonusid1325/baklava-arch/releases)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-blue.svg)](LICENSE)

</div>

---

## Overview

Baklava Linux is a custom Arch Linux live/installer ISO featuring:

- **Hyprland** — tiling Wayland compositor
- **Quickshell** — custom shell widgets
- **Catppuccin Mocha** — consistent theming across GRUB, terminal, and desktop
- **TUI Installer** — a beautiful terminal installer built with [Bubble Tea](https://github.com/charmbracelet/bubbletea)

## Repository Structure

This is a **mono-repo** with three git submodules:

| Submodule | Description | Repo |
|-----------|-------------|------|
| [`baklava/`](baklava/) | Archiso profile — packages, airootfs, GRUB config | [sonusid1325/baklava](https://github.com/sonusid1325/baklava) |
| [`linux_insatller/`](linux_insatller/) | Go TUI installer (Bubble Tea) | [sonusid1325/BaklavaInstaller](https://github.com/sonusid1325/BaklavaInstaller) |
| [`dots-hyprland/`](dots-hyprland/) | Dotfiles — Hyprland, Quickshell, Fish, themes | [sonusid1325/dots-hyprland](https://github.com/sonusid1325/dots-hyprland) |

Additionally, **prebuilt custom packages** (`baklava-repo`) are hosted as assets on the [`baklava-repo` GitHub Release](https://github.com/sonusid1325/baklava-arch/releases/tag/baklava-repo).

```
baklava-arch/
├── .github/workflows/     CI/CD (build, release, package repo)
├── baklava/               Archiso profile (submodule)
│   ├── airootfs/          Root filesystem overlay
│   ├── grub/              GRUB config + Catppuccin theme
│   ├── packages.x86_64    Live ISO package list
│   ├── profiledef.sh      Archiso profile definition
│   └── Makefile           Build orchestration
├── linux_insatller/       Go TUI installer (submodule)
├── dots-hyprland/         Dotfiles & setup scripts (submodule)
├── baklava-repo/          Prebuilt packages (NOT in git — see Releases)
├── Makefile               Root build orchestration
├── run_vm.sh              QEMU test helper
└── VERSION                Current release version
```

## Prerequisites

| Tool | Purpose |
|------|---------|
| `archiso` | Build the ISO |
| `go` ≥ 1.22 | Compile the TUI installer |
| `qemu-full` + `edk2-ovmf` | Test in a VM |
| `git` | Clone with submodules |

Install on Arch Linux:
```bash
sudo pacman -S archiso go qemu-full edk2-ovmf git base-devel
```

## Quick Start

```bash
# Clone with all submodules
git clone --recurse-submodules https://github.com/sonusid1325/baklava-arch.git
cd baklava-arch

# Build the ISO (requires root for mkarchiso)
sudo make iso

# Boot in a QEMU VM
make vm
```

## Make Targets

| Target | Description |
|--------|-------------|
| `make init` | Initialize/update git submodules |
| `make installer` | Build the Go TUI installer binary |
| `make iso` | Build the full ISO (calls installer + mkarchiso) |
| `make vm` | Boot the built ISO in QEMU |
| `make clean` | Remove build artifacts |
| `make version` | Print current version |
| `make tag` | Create a git tag from VERSION and push |

## Releasing a New Version

1. Update the `VERSION` file
2. Commit and push to `main`
3. Create and push a tag:
   ```bash
   make tag
   ```
4. GitHub Actions will automatically build the ISO and create a Release

## License

This project is licensed under the [GNU General Public License v3.0](LICENSE).
