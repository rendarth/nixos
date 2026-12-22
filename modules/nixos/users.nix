{ pkgs, ... }:

let
  # Switch to "git@github.com:rendarth/agent-library.git" if using SSH keys.
  agentLibraryRepo = "https://github.com/rendarth/agent-library.git";
in
{
  # ---------------------------------------------------------------------------
  # Shell & CLI Helpers
  # ---------------------------------------------------------------------------
  programs.fish.enable = true;

  programs.nh = {
    enable = true;
    flake = "/etc/nixos";
  };

  # ---------------------------------------------------------------------------
  # User Account
  # ---------------------------------------------------------------------------
  # User account (set password after install with `passwd pat`)
  users.users.pat = {
    isNormalUser = true;
    description = "Pat";
    home = "/home/pat";
    shell = pkgs.fish;
    extraGroups = [ "wheel" "networkmanager" "libvirtd" "dialout" ];
  };

  # ---------------------------------------------------------------------------
  # User Sync Services
  # ---------------------------------------------------------------------------
  # Auto-clone and sync shared agent-library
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
      REPO_URL="${agentLibraryRepo}"

      if [ ! -d "$REPO/.git" ]; then
        mkdir -p "$HOME/AI"
        if ! GIT_TERMINAL_PROMPT=0 git clone "$REPO_URL" "$REPO"; then
          echo "agent-library-sync: skipping clone ($REPO_URL) — Git credentials or SSH key not configured yet."
          echo "agent-library-sync: run 'gh auth login' (or configure SSH keys), then retry."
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

  # ---------------------------------------------------------------------------
  # placeholder comment section
  # ---------------------------------------------------------------------------
}
