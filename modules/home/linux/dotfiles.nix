{ config, lib, ... }:

let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  link = config.lib.file.mkOutOfStoreSymlink;

  # Live-editable configs kept out-of-store while ricing (instant reload, no rebuild)
  linuxXdgItems = [
    "mango"
    "matugen"
    "qt5ct"
    "qt6ct"
    "Thunar"
    "cava"
  ];
in
{
  xdg.configFile = lib.genAttrs linuxXdgItems (name: {
    source = link "${dotfilesDir}/.config/${name}";
  });
}
