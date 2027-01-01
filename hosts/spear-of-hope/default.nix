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

  environment.systemPackages = [pkgs.cifs-utils];

  fileSystems."/home/pat/Shares/Data" = {
  	device = "//10.10.1.70/Data";
  	fsType = "cifs";
  	options = [
  		"credentials=/root/.smb-nas"
  		"uid=1000"
  		"gid=100"
  		"file_mode=0664"
  		"dir_mode=0775"
  		"x-systemd.automount"
  		"noauto"
  		"nofail"
  		"x-systemd.idle-timeout=600"
  		"x-systemd.device-timeout=15s"
  		"x-systemd.mount-timeout=15s"
  	];
  };

  fileSystems."/home/pat/Shares/NAS" = {
         device = "//10.10.1.70/NAS";
         fsType = "cifs";
         options = [
           "credentials=/root/.smb-nas"
           "uid=1000"
           "gid=100"
           "file_mode=0664"
           "dir_mode=0775"
           "x-systemd.automount"
           "noauto"
           "nofail"
           "x-systemd.idle-timeout=600"
           "x-systemd.device-timeout=15s"
           "x-systemd.mount-timeout=15s"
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
  # Desktop Compositor & Monitors (host-specific)
  # ---------------------------------------------------------------------------
  # Monitors: HDMI-A-1 (Dell, 2560x1440@59.951, left) + DP-2 (LG, 2560x1440@164.958, VRR, right)
  my.desktop.wms = [ "niri" "mango" ]; # add "hyprland" or "umbriel" anytime

  # ---------------------------------------------------------------------------
  # Home Manager
  # ---------------------------------------------------------------------------
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs; };
    users.pat = {
      imports = [ ../../modules/home/linux ];
      my.shell.active = "quickshell"; # "quickshell" | "noctalia" | "waybar" | "none"
    };
  };

  system.stateVersion = "26.11";

  # ---------------------------------------------------------------------------
  # placeholder comment section
  # ---------------------------------------------------------------------------
}
