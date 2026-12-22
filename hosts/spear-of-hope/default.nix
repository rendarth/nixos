# Host configuration for spear-of-hope (ASUS ROG NUC14SRK)
{ pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    inputs.home-manager.nixosModules.home-manager
    ../../modules/nixos/core.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/users.nix
    ../../modules/nixos/gaming.nix
    ../../modules/nixos/containers.nix
    ../../modules/nixos/services.nix
    ../../modules/nixos/apps.nix
  ];

  # ---------------------------------------------------------------------------
  # Hostname
  # ---------------------------------------------------------------------------
  networking.hostName = "spear-of-hope";

  # ---------------------------------------------------------------------------
  # Bootloader, Kernel & Swap
  # ---------------------------------------------------------------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_zen;

  # Store VRAM on disk during sleep instead of RAM so there are no wake issues
  boot.kernelParams = [ "nvidia.NVreg_TemporaryFilePath=/var/tmp" ];

  # swappiness 2 tha max
  boot.kernel.sysctl = {
    "vm.swappiness" = 150;
  };

  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };

  # ---------------------------------------------------------------------------
  # Secondary Filesystems & Mounts
  # ---------------------------------------------------------------------------
  # Secondary btrfs NVMe drives (nofail so boot never hangs if detached)
  fileSystems."/mnt/enterprise" = {
    device = "/dev/disk/by-uuid/acd47ded-b2d0-44e0-858a-034af5c4fc64";
    fsType = "btrfs";
    options = [
      "noatime"
      "compress=zstd:1"
      "ssd"
      "discard=async"
      "space_cache=v2"
      "nofail"
      "x-systemd.device-timeout=15s"
      "x-gvfs-show"
    ];
  };

  fileSystems."/mnt/rocinante" = {
    device = "/dev/disk/by-uuid/88d356af-3357-46d8-a9d6-1a917089ce66";
    fsType = "btrfs";
    options = [
      "noatime"
      "compress=zstd:1"
      "ssd"
      "discard=async"
      "space_cache=v2"
      "nofail"
      "x-systemd.device-timeout=15s"
      "x-gvfs-show"
    ];
  };

  # ---------------------------------------------------------------------------
  # Graphics & NVIDIA
  # ---------------------------------------------------------------------------
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    powerManagement.enable = true;
  };

  # Enables NVIDIA CDI (--device nvidia.com/gpu=all) inside Podman/Distrobox.
  hardware.nvidia-container-toolkit.enable = true;

  # ---------------------------------------------------------------------------
  # Home Manager
  # ---------------------------------------------------------------------------
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs; };
    users.pat = import ../../modules/home;
  };

  system.stateVersion = "26.11";

  # ---------------------------------------------------------------------------
  # placeholder comment section
  # ---------------------------------------------------------------------------
}
