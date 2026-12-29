{ config, lib, ... }:

let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  link = config.lib.file.mkOutOfStoreSymlink;

  linuxXdgItems = [
    "mango"
    "dms"
    "gtk-3.0"
    "gtk-4.0"
    "qt5ct"
    "qt6ct"
    "matugen"
    "fontconfig/fonts.conf"
    "mimeapps.list"
    "xdg-terminals.list"
    "Thunar"
    "cava"
  ];
in
{
  xdg.configFile =
    (lib.genAttrs linuxXdgItems (name: {
      source = link "${dotfilesDir}/.config/${name}";
    }))
    // {
      "DankMaterialShell".source = link "${dotfilesDir}/.config/dms";
    };

  home.file.".gtkrc-2.0".source = link "${dotfilesDir}/.gtkrc-2.0";
}
