# Shared desktop plumbing: SDDM, Thunar + gvfs/tumbler, portals, keyring, dotfiles.
{ pkgs, ... }:

{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # File manager, mounting, thumbnails, and keyring auto-unlock
  programs.dconf.enable = true;
  programs.thunar.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  environment.systemPackages = with pkgs; [
    adw-gtk3
    alacritty
    capitaine-cursors
    ffmpegthumbnailer
    file-roller
    libsForQt5.qt5ct
    qt6Packages.qt6ct
    xdg-utils
  ];

  # Auto-clone and link desktop dotfiles (MangoWM, DMS, Alacritty, Fish, Starship)
  systemd.user.services.dotfiles-sync = {
    description = "Clone/pull dotfiles and refresh ~/.config symlinks";
    after = [ "network-online.target" ];
    wantedBy = [ "default.target" ];
    path = with pkgs; [ bash git gh openssh coreutils ];
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      REPO="$HOME/dotfiles"
      if [ ! -d "$REPO/.git" ]; then
        git clone https://github.com/rendarth/dotfiles.git "$REPO"
      else
        git -C "$REPO" pull --rebase --autostash || true
      fi
      # Ensure DMS wallpaper directories exist on fresh installs
      mkdir -p "$HOME/Pictures/Wallpapers/.all"
      exec bash "$REPO/bootstrap.sh"
    '';
  };
}
