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

  # Declarative launchd user agents for SketchyBar and JankyBorders
  launchd.user.agents = {
    sketchybar = {
      serviceConfig = {
        ProgramArguments = [ "/opt/homebrew/bin/sketchybar" ];
        RunAtLoad = true;
        KeepAlive = true;
        ProcessType = "Interactive";
        EnvironmentVariables = {
          PATH = "/opt/homebrew/bin:/run/current-system/sw/bin:/usr/bin:/bin";
        };
      };
    };

    jankyborders = {
      serviceConfig = {
        ProgramArguments = [
          "/opt/homebrew/bin/borders"
          "active_color=0xff89b4fa"
          "inactive_color=0xff45475a"
          "width=4.0"
        ];
        RunAtLoad = true;
        KeepAlive = true;
        ProcessType = "Interactive";
      };
    };
  };
}
