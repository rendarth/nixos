{ config, lib, pkgs, ... }:

let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  link = config.lib.file.mkOutOfStoreSymlink;

  sharedXdgItems = [
    "alacritty"
    "fastfetch"
    "btop"
    "starship.toml"
  ];
in
{
  home.activation.cloneDotfiles = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    if [ ! -d "${dotfilesDir}/.git" ]; then
      ${pkgs.git}/bin/git clone https://github.com/rendarth/dotfiles.git "${dotfilesDir}" || true
    else
      ${pkgs.git}/bin/git -C "${dotfilesDir}" pull --ff-only || true
    fi
    mkdir -p "${config.home.homeDirectory}/Pictures/Wallpapers/.all"
  '';

  xdg.configFile = lib.genAttrs sharedXdgItems (name: {
    source = link "${dotfilesDir}/.config/${name}";
  });
}
