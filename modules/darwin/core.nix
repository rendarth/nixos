{ pkgs, inputs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  agentLibraryRepo = "https://github.com/rendarth/agent-library.git";
in
{
  imports = [
    inputs.spicetify-nix.darwinModules.default
  ];
  # Determinate Nix manages the Nix daemon and nix.conf on voyager
  nix.enable = false;

  nixpkgs.config.allowUnfree = true;

  # Fish shell
  programs.fish.enable = true;
  environment.shells = [ pkgs.fish ];

  # Touch ID for sudo
  security.pam.services.sudo_local.touchIdAuth = true;

  # System packages (GUI apps via Nix symlinked into /Applications/Nix Apps; dev containers via OrbStack)
  environment.systemPackages = with pkgs; [
    alacritty
    brave-origin
    devcontainer
    duti
    nh
  ];

  environment.variables = {
    NH_DARWIN_FLAKE = "/etc/nix-darwin";
  };

  # Fonts for Alacritty, Starship, and SketchyBar (parity with spear-of-hope)
  fonts.packages = with pkgs; [
    nerd-fonts.iosevka
    nerd-fonts.jetbrains-mono
    noto-fonts-color-emoji
  ];

  # Spicetify (installs Spotify automatically; parity with spear-of-hope)
  programs.spicetify = {
    enable = true;
    enabledExtensions = with spicePkgs.extensions; [
      hidePodcasts
    ];
    theme = spicePkgs.themes.sleek;
  };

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

    raycast = {
      serviceConfig = {
        ProgramArguments = [ "/usr/bin/open" "-g" "-a" "Raycast" ];
        RunAtLoad = true;
      };
    };

    notunes = {
      serviceConfig = {
        ProgramArguments = [ "/usr/bin/open" "-g" "-a" "noTunes" ];
        RunAtLoad = true;
      };
    };

    agent-library-sync = {
      serviceConfig = {
        ProgramArguments = [
          "/bin/bash"
          "-c"
          ''
            set -euo pipefail
            REPO="$HOME/AI/agent-library"
            REPO_URL="${agentLibraryRepo}"
            if [ ! -d "$REPO/.git" ]; then
              mkdir -p "$HOME/AI"
              GIT_TERMINAL_PROMPT=0 git clone "$REPO_URL" "$REPO" || exit 0
            fi
            if [ -f "$REPO/sync.sh" ]; then
              exec bash "$REPO/sync.sh"
            fi
          ''
        ];
        RunAtLoad = true;
        StartInterval = 3600;
        EnvironmentVariables = {
          PATH = "/run/current-system/sw/bin:/etc/profiles/per-user/pat/bin:/opt/homebrew/bin:/usr/bin:/bin";
        };
      };
    };
  };
}
