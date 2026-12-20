# AI apps
{ pkgs, ... }:

## services and daemons.. Drops it into the PATH
{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
  };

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
      REPO="$HOME/AI/agent-library"
      if [ ! -d "$REPO/.git" ]; then
        mkdir -p "$HOME/AI"
        git clone https://github.com/rendarth/agent-library.git "$REPO"
      fi
      exec bash "$REPO/sync.sh"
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
}
