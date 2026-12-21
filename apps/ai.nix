# AI apps
{ config, lib, pkgs, ... }:

let
  repoUrl =
    if config.voyager.agentLibrary.useSsh
    then "git@github.com:rendarth/agent-library.git"
    else "https://github.com/rendarth/agent-library.git";
in
{
  options.voyager.agentLibrary.useSsh = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Use SSH instead of HTTPS when cloning rendarth/agent-library.";
  };

  config = {
    ## services and daemons.. Drops it into the PATH
#    services.ollama = {
 #     enable = lib.mkDefault true;
  #    package = pkgs.ollama-cuda;
   # };

    ## packages
    environment.systemPackages = with pkgs; [
      antigravity-cli
      opencode
      voxtype
    ];

    # Auto-clone and sync shared AI skills/rules (~/AI/agent-library)
    systemd.user.services.agent-library-sync = {
      description = "Sync agent-library skills and refresh symlinks";
      after = [ "network-online.target" ];
      path = with pkgs; [ bash git gh openssh coreutils ];
      serviceConfig = {
        Type = "oneshot";
      };
      script = ''
        set -euo pipefail
        REPO="$HOME/AI/agent-library"
        REPO_URL="${repoUrl}"

        if [ ! -d "$REPO/.git" ]; then
          mkdir -p "$HOME/AI"
          if ! GIT_TERMINAL_PROMPT=0 git clone "$REPO_URL" "$REPO"; then
            echo "agent-library-sync: skipping clone ($REPO_URL) — Git credentials or SSH key not configured yet."
            echo "agent-library-sync: run 'gh auth login' (or configure SSH keys and set voyager.agentLibrary.useSsh = true), then retry."
            exit 0
          fi
        fi

        if [ -f "$REPO/sync.sh" ]; then
          exec bash "$REPO/sync.sh"
        fi
      '';
    };

    systemd.user.timers.agent-library-sync = {
      description = "Hourly agent-library sync";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnStartupSec = "2m";
        OnUnitActiveSec = "1h";
        Persistent = true;
      };
    };
  };
}
