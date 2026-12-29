{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Core apps (Linux)
    brave-origin
    vesktop
    libreoffice
    filezilla
    qbittorrent
    obsidian

    # Dev (Linux)
    vscodium

    # AI (Linux)
    antigravity-cli
    voxtype
    herdr
  ];
}
