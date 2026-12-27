{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Core apps
    brave-origin
    vesktop
    libreoffice
    filezilla
    qbittorrent
    obsidian

    # Dev & CLI
    vscodium
    git
    gh
    jq
    ripgrep
    rsync
    rclone
    wget
    unzip
    _7zz-rar
    micro
    btop
    fastfetch

    # AI
    antigravity-cli
    opencode
    voxtype
    herdr
  ];
}
