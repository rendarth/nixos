{ ... }:

{
  imports = [
    ./packages.nix
    ./shell.nix
    ./distrobox.nix
    ./dotfiles.nix
  ];

  home = {
    username = "pat";
    homeDirectory = "/home/pat";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
