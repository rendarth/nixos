# Podman, Distrobox, nix-ld.
{ pkgs, ... }:

{
  virtualisation.containers.enable = true;

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # Distrobox has no NixOS module; install CLI tools as packages.
  environment.systemPackages = with pkgs; [
    distrobox
    podman-compose
  ];

  # Lets non-Nix binaries from Distrobox find libraries via NIX_LD.
  programs.nix-ld.enable = true;

  # Enables NVIDIA CDI (--device nvidia.com/gpu=all) inside Podman/Distrobox.
  hardware.nvidia-container-toolkit.enable = true;
}
