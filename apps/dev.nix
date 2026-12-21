# Editor, Git/hosting CLI and shell tools.
{ pkgs, ... }:

## stuff I use for dev stuff. Keep mise and whatnot in distrobox because it is a pain in the ass
{
  environment.systemPackages = with pkgs; [
    vscodium
    git
    gh
    jq
    ripgrep
    rsync
    rclone
    wget
    unzip
    micro
    btop
    fastfetch
    distroshelf
  ];
}
