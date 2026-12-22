{ config, lib, pkgs, ... }:

let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  link = config.lib.file.mkOutOfStoreSymlink;

  xdgItems = [
    "mango"
    "dms"
    "alacritty"
    "gtk-3.0"
    "gtk-4.0"
    "qt5ct"
    "qt6ct"
    "matugen"
    "fontconfig/fonts.conf"
    "mimeapps.list"
    "xdg-terminals.list"
    "Thunar"
    "fastfetch"
    "btop"
    "cava"
    "starship.toml"
  ];
in
{
  home.activation.cloneDotfiles = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    if [ ! -d "${dotfilesDir}/.git" ]; then
      ${pkgs.git}/bin/git clone https://github.com/rendarth/dotfiles.git "${dotfilesDir}" || true
    fi
    mkdir -p "${config.home.homeDirectory}/Pictures/Wallpapers/.all"
  '';

  xdg.configFile =
    (lib.genAttrs xdgItems (name: {
      source = link "${dotfilesDir}/.config/${name}";
    }))
    // {
      "DankMaterialShell".source = link "${dotfilesDir}/.config/dms";
    };

  home.file.".gtkrc-2.0".source = link "${dotfilesDir}/.gtkrc-2.0";
}
