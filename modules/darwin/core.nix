{ pkgs, ... }:

{
  # Determinate Nix manages the Nix daemon and nix.conf on voyager
  nix.enable = false;

  nixpkgs.config.allowUnfree = true;

  # Fish shell
  programs.fish.enable = true;
  environment.shells = [ pkgs.fish ];

  # Touch ID for sudo
  security.pam.services.sudo_local.touchIdAuth = true;

  # System packages (Alacritty via Nix since Homebrew disabled the unsigned cask; dev containers via OrbStack)
  environment.systemPackages = with pkgs; [
    alacritty
    devcontainer
  ];

  # Fonts for Alacritty, Starship, and SketchyBar
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];
}
