#  NixOS Configuration

Flattened NixOS flake configuration for **spear-of-hope** (ASUS ROG NUC14SRK) and **voyager** (Macbook Air M4).

## Layout

```text
flake.nix                   Flake inputs and `voyager` system entry point
flake.lock                  Pinned input revisions
configuration.nix           All system config, services, Flatpaks, packages, and sync units
install.sh                  Interactive bootstrap installer for the NixOS Minimal ISO
```

## Usage

Rebuild and switch on the host (with `nh` or `nixos-rebuild`):

```sh
nh os switch
# or
sudo nixos-rebuild switch --flake /etc/nixos#voyager
```

Update flake inputs:

```sh
nix flake update --flake /etc/nixos
```

Fresh install from the NixOS Minimal ISO:

```sh
curl -fsSL https://raw.githubusercontent.com/rendarth/nixos/main/install.sh -o install.sh
sudo bash install.sh
```
