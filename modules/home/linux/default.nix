{ ... }:

{
  imports = [
    ../common
    ./packages.nix
    ./dotfiles.nix
    ./distrobox.nix
  ];

  home.homeDirectory = "/home/pat";
}
