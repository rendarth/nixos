# PLACEHOLDER — replaced during install by:
#   nixos-generate-config --root /mnt
#
# Uses lib.mkDefault for root filesystem so flake eval/dry-run works before install.
{ lib, ... }:

{
  imports = [ ];

  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };
}
