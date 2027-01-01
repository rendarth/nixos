{ pkgs, inputs, ... }:

let
  kwepaperpicker = inputs.kwepaperpicker.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    ./wm.nix
  ];
  # ---------------------------------------------------------------------------
  # Wayland Environment
  # ---------------------------------------------------------------------------
  # Wayland overrides for apps that default to X11.
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    GDK_BACKEND = "wayland,x11";
    QT_QPA_PLATFORM = "wayland;xcb";
  };

  # ---------------------------------------------------------------------------
  # Audio (PipeWire)
  # ---------------------------------------------------------------------------
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # Use the `pw-jack <cmd>` wrapper when JACK compatibility is needed.
    wireplumber.enable = true;
  };

  # ---------------------------------------------------------------------------
  # Desktop, WM & Shell
  # ---------------------------------------------------------------------------
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.displayManager.autoLogin = {
    enable = true;
    user = "pat";
  };

  programs.dux-shell.enable = true;

  # File manager, mounting, thumbnails, and keyring auto-unlock
  programs.dconf.enable = true;
  programs.thunar.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  environment.systemPackages = (with pkgs; [
    adw-gtk3
    alacritty
    capitaine-cursors
    ffmpegthumbnailer
    file-roller
    libsForQt5.qt5ct
    qt6Packages.qt6ct
    xdg-utils
    pavucontrol
    kooha
    fluxer-bin
    matugen
  ]) ++ [
    kwepaperpicker
  ];

  # ---------------------------------------------------------------------------
  # placeholder comment section
  # ---------------------------------------------------------------------------
}
