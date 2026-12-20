# Bare-metal host profile: voyager (ASUS ROG NUC14SRK)
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/graphics.nix
  ];

  # Cisco Duo PAM for passwordless sudo (requires /etc/duo/skey on host)
  voyager.duo.enable = true;

  # Allow non-root FUSE mounts (e.g. rclone) to use --allow-other
  programs.fuse.userAllowOther = true;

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
}
