# Multi-Host Nix Configuration

Unified Nix flake for:
- **spear-of-hope** — ASUS ROG NUC14SRK (`x86_64-linux`, NixOS, MangoWM + DMS)
- **voyager** — Apple M4 MacBook Air (`aarch64-darwin`, macOS + nix-darwin, AeroSpace + JankyBorders + SketchyBar)

## Layout

```text
flake.nix                   Flake inputs and host entry points (spear-of-hope, voyager)
flake.lock                  Pinned input revisions
GLOSSARY.md                 Domain terminology for hosts and configuration layers
docs/adr/                   Architecture Decision Records
hosts/
  spear-of-hope/            NixOS desktop host config
  voyager/                  nix-darwin laptop host config
modules/
  nixos/                    NixOS system modules (spear-of-hope)
  darwin/                   nix-darwin system modules (voyager: Homebrew, macOS defaults)
  home/
    common/                 Shared Home Manager modules (fish, starship, CLI tools, shared dotfiles)
    linux/                  Linux-only Home Manager modules (distrobox, Linux apps & dotfiles)
    darwin/                 macOS-only Home Manager modules (AeroSpace, JankyBorders, SketchyBar)
```

## Usage

### On `spear-of-hope` (NixOS)

```sh
sudo nixos-rebuild switch --flake /etc/nixos#spear-of-hope
```

### On `voyager` (macOS / nix-darwin)

Initial bootstrap (requires Nix and Homebrew):

```sh
nix --extra-experimental-features "nix-command flakes" run nix-darwin -- switch --flake /etc/nix-darwin#voyager
```

Subsequent rebuilds:

```sh
darwin-rebuild switch --flake /etc/nix-darwin#voyager
```

Update flake inputs:

```sh
nix flake update
```
