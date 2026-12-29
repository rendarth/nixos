# Multi-Host Nix Configuration

Unified Nix flake managing Pat's desktop (**spear-of-hope**) and laptop (**voyager**) with shared Home Manager modules and platform-specific system layers.

## Language

### Hosts

**spear-of-hope**:
Pat's primary multi-monitor desktop (ASUS ROG NUC14SRK, `x86_64-linux`), running NixOS with MangoWM and DMS.
_Avoid_: voyager (legacy misnomer in old NixOS README)

**voyager**:
Pat's laptop (Apple M4 MacBook Air, `aarch64-darwin`), running macOS with nix-darwin, Homebrew casks, and a laptop-friendly AeroSpace + JankyBorders + SketchyBar rice.
_Avoid_: pats-MacBook-Air, MacBook Pro

### Configuration Layers

**Common Home Layer**:
The cross-platform Home Manager modules shared by both **spear-of-hope** and **voyager** (shell, Starship, shared CLI tools, and cross-platform dotfiles).
_Avoid_: shared config, global config

**Platform Layer**:
Host-OS-specific system and Home Manager modules (`nixos` for **spear-of-hope**, `darwin` for **voyager**) that isolate OS-dependent packages, services, and window management.

**Dotfiles Repo**:
The external `rendarth/dotfiles` Git repository cloned into `~/dotfiles` and symlinked for cross-platform tool configs (Alacritty, Fastfetch, btop, Starship).
