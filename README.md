# Voyager NixOS configuration

Classic, single-directory config. `configuration.nix` is the hub: bootloader,
users, networking and imports. Features are split into `modules/`, apps into
`apps/`.

```
configuration.nix          hub (bootloader, users, networking, imports)
hardware-configuration.nix placeholder — replace via nixos-generate-config
modules/
  kernel.nix               Zen kernel, zram, sysctl
  graphics.nix             NVIDIA, Wayland env vars
  audio.nix                PipeWire + WirePlumber
  desktop.nix              SDDM, MangoWM/DMS gaps, Thunar, portals
  gaming.nix               Steam, Gamemode, Heroic
  containers.nix           Podman, Distrobox, nix-ld
  services.nix             daemon configs (Ollama first); apps stay in apps/
apps/
  daily.nix                Brave Origin, Vesktop, Spotify, LibreOffice, FileZilla
  dev.nix                  VSCodium, Git, gh, CLI tools
  ai.nix                   Antigravity CLI, Ollama (CUDA), OpenCode
```

The Arch manifests and `diff-drift.sh` remain as reference only.

On a NixOS host:

```sh
sudo nixos-rebuild test -I nixos-config=/home/pat/nixos/configuration.nix
```

Nix is not installed on this CachyOS host, so nothing has been evaluated.
Open gaps: replace the hardware placeholder, credential strategy for
`users.users.pat`, MangoWM/DMS packages, NetworkManager profiles, CIFS mounts,
firewall exceptions and secrets.

The previous flat multi-module config is backed up in `/tmp/opencode/nixos-old/`.
