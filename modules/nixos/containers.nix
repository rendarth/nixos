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

  # Lets non-Nix binaries from Distrobox find libraries via NIX_LD.
  programs.nix-ld.enable = true;

  # Allow rootless Podman/Distrobox (--userns=keep-id, container root = subuid 100000)
  # to traverse into container overlay storage even when /home/pat is 0700.
  systemd.tmpfiles.rules = [
    "a+ /home/pat - - - - u:100000:--x"
    "a+ /home/pat/.local - - - - u:100000:--x"
    "a+ /home/pat/.local/share/containers - - - - u:100000:--x"
    "a+ /home/pat/.local/share/containers/storage - - - - u:100000:--x"
  ];

  # KVM/QEMU
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  environment.systemPackages = with pkgs; [
    devcontainer
    distrobox
    podman-compose
  ];

  # ---------------------------------------------------------------------------
  # placeholder comment section
  # ---------------------------------------------------------------------------
}
