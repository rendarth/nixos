# Main hub: bootloader, users, networking, and imports only.
# Feature modules live in ./modules and ./apps.
{ pkgs, ... }:

{
  imports = [
    # --- Bare-metal (voyager) ---
    # ./hardware-configuration.nix
    # ./modules/graphics.nix

    # --- VM testing (uncomment hardware-configuration.nix after nixos-generate-config in VM) ---
    ./hardware-configuration.nix
    ./modules/vm.nix

    ./modules/kernel.nix
    ./modules/audio.nix
    ./modules/desktop.nix
    ./modules/gaming.nix
    ./modules/containers.nix
    ./modules/services.nix

    ./apps/daily.nix
    ./apps/dev.nix
    ./apps/ai.nix
  ];

  # Steam, NVIDIA, Spotify, Antigravity CLI, etc.
  nixpkgs.config.allowUnfree = true;

  # Flakes & Punktfunk binary cache
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [ "https://nix.unom.io" ];
    extra-trusted-public-keys = [
      "punktfunk-cache-1:yhOJmHxzg6tzXpxSFzlYn6Pc6r0jHprsWqt8MZC654o="
    ];
  };

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Hostname and time
  networking.hostName = "voyager";
  time.timeZone = "America/Phoenix";

  # Networking
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  services.resolved.enable = true;

  # Shell
  programs.fish.enable = true;
  programs.starship.enable = true;

  # User account (set password after install with `passwd pat`)
  users.users.pat = {
    isNormalUser = true;
    description = "Pat";
    home = "/home/pat";
    shell = pkgs.fish;
    extraGroups = [ "wheel" "networkmanager" "libvirtd" "dialout" ];
  };

  system.stateVersion = "26.11";
}
