{ pkgs, ... }:

{
  imports = [
    ../common
    ./packages.nix
    ./dotfiles.nix
    ./distrobox.nix
    ./shells.nix
  ];

  home.homeDirectory = "/home/pat";

  # ---------------------------------------------------------------------------
  # GTK & Cursor
  # ---------------------------------------------------------------------------
  gtk = {
    enable = true;

    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };

    iconTheme = {
      name = "Win11-black";
    };

    cursorTheme = {
      name = "capitaine-cursors";
      package = pkgs.capitaine-cursors;
      size = 24;
    };

    font = {
      name = "Sans";
      size = 10;
    };

    gtk3 = {
      bookmarks = [
        "file:///home/pat/Downloads Downloads"
        "file:///mnt/enterprise enterprise"
        "file:///mnt/rocinante rocinante"
        "file:///home/pat/Shares Shares"
      ];
      extraConfig = {
        gtk-application-prefer-dark-theme = true;
        gtk-button-images = true;
        gtk-cursor-blink = true;
        gtk-cursor-blink-time = 1000;
        gtk-decoration-layout = "icon:minimize,maximize,close";
        gtk-enable-animations = true;
        gtk-menu-images = true;
        gtk-primary-button-warps-slider = true;
        gtk-sound-theme-name = "ocean";
        gtk-toolbar-style = 3;
        gtk-xft-dpi = 98304;
      };
    };

    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = true;
      gtk-cursor-blink = true;
      gtk-cursor-blink-time = 1000;
      gtk-decoration-layout = "icon:minimize,maximize,close";
      gtk-enable-animations = true;
      gtk-primary-button-warps-slider = true;
      gtk-sound-theme-name = "ocean";
      gtk-xft-dpi = 98304;
    };

    gtk2.extraConfig = ''
      gtk-enable-animations=1
      gtk-primary-button-warps-slider=1
      gtk-toolbar-style=3
      gtk-menu-images=1
      gtk-button-images=1
      gtk-cursor-blink-time=1000
      gtk-cursor-blink=1
      gtk-sound-theme-name="ocean"
    '';
  };

  home.pointerCursor = {
    name = "capitaine-cursors";
    package = pkgs.capitaine-cursors;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # ---------------------------------------------------------------------------
  # XDG MIME & Default Terminal
  # ---------------------------------------------------------------------------
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "thunar.desktop";
      "application/x-gnome-saved-search" = "thunar.desktop";
      "x-scheme-handler/sftp" = "thunar.desktop";
      "x-scheme-handler/smb" = "thunar.desktop";
      "x-scheme-handler/trash" = "thunar.desktop";

      "text/html" = "brave-browser.desktop";
      "application/xhtml+xml" = "brave-origin.desktop";
      "x-scheme-handler/http" = "brave-browser.desktop";
      "x-scheme-handler/https" = "brave-browser.desktop";
      "x-scheme-handler/about" = "brave-browser.desktop";
      "x-scheme-handler/unknown" = "brave-browser.desktop";

      "x-scheme-handler/discord" = "vesktop.desktop";
      "x-scheme-handler/mailto" = "io.github.billsecond.mailcraft.desktop";
      "x-scheme-handler/recomplauncher" = "recomplauncher-handler.desktop";

      "text/plain" = "ai.storyteller.wordcraft.desktop";
      "text/markdown" = "ai.storyteller.wordcraft.desktop";
      "text/x-shellscript" = "codium.desktop";
      "application/x-zerosize" = "codium.desktop";

      "model/3mf" = "com.orcaslicer.OrcaSlicer.desktop";
      "video/matroska" = "org.kde.haruna.desktop";
    };
  };

  xdg.configFile."xdg-terminals.list".text = "Alacritty.desktop\n";

  # ---------------------------------------------------------------------------
  # Services
  # ---------------------------------------------------------------------------
  systemd.user.services.voxtype = {
    Unit = {
      Description = "Voxtype push-to-talk voice-to-text daemon";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" "pipewire.service" ];
    };
    Service = {
      ExecStart = "${pkgs.voxtype}/bin/voxtype daemon";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
