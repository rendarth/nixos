# System daemons, timers, and PAM auth.
{ config, lib, pkgs, ... }:

{
  options.voyager.duo.enable = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Enable Cisco Duo PAM authentication for sudo (requires /etc/duo/skey).";
  };

  config = {
    # SSD maintenance
    services.fstrim.enable = true;

    # Hardware & power
    hardware.bluetooth.enable = true;
    services.power-profiles-daemon.enable = true;
    systemd.oomd.enable = true;

    # VPN
    services.mullvad-vpn = {
      enable = true;
      gui.enable = true;
    };

    # Cisco Duo for passwordless sudo
    security.duosec = lib.mkIf config.voyager.duo.enable {
      pam.enable = true;
      integrationKey = "YOUR_IKEY";
      secretKeyFile = "/etc/duo/skey";
      host = "api-XXXXXXXX.duosecurity.com";
      autopush = true;
      failmode = "safe";
    };

    security.pam.services.sudo.rules.auth.duo = lib.mkIf config.voyager.duo.enable {
      enable = true;
      control = "sufficient";
      modulePath = "${pkgs.duo-unix}/lib/security/pam_duo.so";
      order = 11000;
    };

    # Declarative Flatpaks (via nix-flatpak)
    services.flatpak = {
      enable = true;
      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
        {
          name = "GeForceNOW";
          location = "https://international.download.nvidia.com/GFNLinux/flatpak/geforcenow.flatpakrepo";
        }
      ];
      packages = [
        "com.github.tchx84.Flatseal"
        {
          appId = "com.nvidia.geforcenow";
          origin = "GeForceNOW";
        }
        "com.onepassword.OnePassword"
        "com.orcaslicer.OrcaSlicer"
        # Not on Flathub (install manually via .flatpak bundle from mailcraft.dev / GitHub releases)
        # "io.github.billsecond.mailcraft"
        "org.jeffvli.feishin"
        "org.gtk.Gtk3theme.adw-gtk3-dark"
        "org.gtk.Gtk3theme.Breeze"
      ];
    };

    # KVM/QEMU
    virtualisation.libvirtd.enable = true;
    programs.virt-manager.enable = true;
  };
}
