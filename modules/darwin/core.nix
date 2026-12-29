{ pkgs, ... }:

{
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      warn-dirty = false;
    };
  };

  nixpkgs.config.allowUnfree = true;

  # Fish shell
  programs.fish.enable = true;
  environment.shells = [ pkgs.fish ];

  # Touch ID for sudo
  security.pam.services.sudo_local.touchIdAuth = true;

  # System packages (dev containers via OrbStack)
  environment.systemPackages = with pkgs; [
    devcontainer
  ];

  # Fonts for Alacritty, Starship, and SketchyBar
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];
}
