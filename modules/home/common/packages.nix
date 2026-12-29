{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Dev & CLI (cross-platform)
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

    # AI (cross-platform)
    antigravity-cli
    opencode

    # Apps (cross-platform)
    filezilla
    qbittorrent
  ];
}
