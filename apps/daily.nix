# Daily desktop apps
{ pkgs, inputs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  # spicetify-nix installs Spotify automatically (do not also add pkgs.spotify)
  programs.spicetify = {
    enable = true;
    # theme = spicePkgs.themes.catppuccin;
    # colorScheme = "mocha";
    # enabledExtensions = with spicePkgs.extensions; [ adblockify hidePodcasts ];
  };

  environment.systemPackages = with pkgs; [
    brave-origin
    vesktop
    libreoffice
    filezilla
    qbittorrent
    obsidian
    
  ];
}
