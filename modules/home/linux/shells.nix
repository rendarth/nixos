{ config, lib, pkgs, ... }:

let
  active = config.my.shell.active;
in
{
  options.my.shell = {
    active = lib.mkOption {
      type = lib.types.enum [ "quickshell" "noctalia" "waybar" "eww" "ironbar" "none" ];
      default = "noctalia";
      description = "Active Wayland desktop shell (decoupled from compositor).";
    };

    quickshellConfig = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Named config under ~/.config/quickshell/<name> when using quickshell.";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (active == "quickshell") {
      programs.quickshell = {
        enable = true;
        activeConfig = config.my.shell.quickshellConfig;
        systemd = {
          enable = true;
          target = "graphical-session.target";
        };
      };
    })

    (lib.mkIf (active == "noctalia") {
      programs.noctalia = {
        enable = true;
        systemd.enable = true;
      };
    })

    (lib.mkIf (active == "waybar") {
      programs.waybar = {
        enable = true;
        systemd.enable = true;
      };
    })

    (lib.mkIf (active == "eww") {
      programs.eww = {
        enable = true;
        systemd = {
          enable = true;
          target = "graphical-session.target";
        };
      };
    })

    (lib.mkIf (active == "ironbar") {
      home.packages = [ pkgs.ironbar ];

      systemd.user.services.ironbar = {
        Unit = {
          Description = "Ironbar Wayland bar";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${pkgs.ironbar}/bin/ironbar";
          Restart = "on-failure";
          RestartSec = 2;
        };
        Install = {
          WantedBy = [ "graphical-session.target" ];
        };
      };
    })
  ];
}
