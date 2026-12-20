# Zen kernel with boot and zram tweaks.
{ pkgs, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_zen;

  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };

  # swappiness 2 tha max
  boot.kernel.sysctl = {
    "vm.swappiness" = 150;
  };
}
