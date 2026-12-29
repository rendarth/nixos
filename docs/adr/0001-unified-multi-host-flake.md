# Unified Multi-Host Flake with Platform Layers

We manage both **spear-of-hope** (NixOS, `x86_64-linux`) and **voyager** (macOS/nix-darwin, `aarch64-darwin`) from a single unified Nix flake rather than separate repositories, so shared shell, CLI, and dotfile changes propagate to both hosts automatically. Platform-specific concerns are isolated into `modules/nixos/`, `modules/darwin/`, `modules/home/linux/`, and `modules/home/darwin/`, while macOS GUI apps use declarative Homebrew casks and macOS ricing uses AeroSpace + JankyBorders + SketchyBar.

## Consequences

- Both hosts share a single `flake.lock`; updating `nixpkgs` updates both machines together.
- `spear-of-hope`'s `/etc/nixos` and `voyager`'s `/etc/nix-darwin` point to this same repository.
- Linux-only packages (e.g., MangoWM, Flatpak, Distrobox) stay strictly in the Linux/NixOS layers and never enter Darwin evaluation.
