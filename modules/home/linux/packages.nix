{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Core apps (Linux)
    brave-origin
    vesktop
    libreoffice
    obsidian

    # Dev (Linux)
    vscodium

    # AI (Linux)
    voxtype
    herdr
  ];
}
