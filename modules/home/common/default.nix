{ ... }:

{
  imports = [
    ./packages.nix
    ./shell.nix
    ./dotfiles.nix
    ./ssh.nix
    ./agents.nix
  ];

  home = {
    username = "pat";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
