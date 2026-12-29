{ pkgs, ... }:

let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  nixConfigPath = if isDarwin then "/etc/nix-darwin" else "/etc/nixos";
  containerRuntime = if isDarwin then "docker" else "podman";
in
{
  programs.fish = {
    enable = true;
    functions = {
      _push_repo = {
        description = "Commit and push a git repository";
        body = ''
          set -l repo $argv[1]

          if test -z "$repo"
            echo "Usage: _push_repo <repo-path>"
            return 1
          end

          if not git -C $repo rev-parse --is-inside-work-tree >/dev/null 2>&1
            echo "Not a git repository: $repo"
            return 1
          end

          if test -z (git -C $repo status --porcelain | string collect)
            echo "No changes in $repo."
            return 0
          end

          git -C $repo status --short
          read -P "Commit message: " msg

          if test -z (string trim -- "$msg")
            echo "Aborted: empty commit message."
            return 1
          end

          git -C $repo add -A
          and git -C $repo commit -m "$msg"
          and git -C $repo push
          and echo "Committed and pushed $repo."
        '';
      };

      pushnix = {
        description = "Commit and push ${nixConfigPath}";
        body = "_push_repo ${nixConfigPath}";
      };

      pushdots = {
        description = "Commit and push ~/dotfiles";
        body = "_push_repo $HOME/dotfiles";
      };

      risa-agy = {
        description = "Launch agy --dangerously-skip-permissions in ~/Projects/risa";
        body = ''
          cd "$HOME/Projects/risa"
          and agy --dangerously-skip-permissions $argv
        '';
      };

      risa-opencode = {
        description = "Launch opencode in ~/Projects/risa";
        body = ''
          cd "$HOME/Projects/risa"
          and opencode $argv
        '';
      };

      dev = {
        description = "Manage the ~/Projects dev container (always scoped to ~/Projects)";
        body = ''
          set -l workspace "$HOME/Projects"
          set -l cmd $argv[1]

          switch "$cmd"
            case up
              devcontainer up --workspace-folder "$workspace" --docker-path ${containerRuntime}
            case down
              set -l ids (${containerRuntime} ps -q --filter "label=devcontainer.local_folder=$workspace")
              if test (count $ids) -eq 0
                echo "No running dev container for $workspace."
                return 0
              end
              ${containerRuntime} stop $ids
            case shell
              devcontainer exec --workspace-folder "$workspace" --docker-path ${containerRuntime} bash
            case exec
              if test (count $argv) -lt 2
                devcontainer exec --workspace-folder "$workspace" --docker-path ${containerRuntime} bash
              else
                devcontainer exec --workspace-folder "$workspace" --docker-path ${containerRuntime} $argv[2..-1]
              end
            case status
              ${containerRuntime} ps --filter "label=devcontainer.local_folder=$workspace"
            case '*'
              echo "Usage: dev <up|down|shell|exec [cmd]|status>"
              echo "Always scoped to $workspace"
              return 1
          end
        '';
      };
    };
  };

  programs.starship.enable = true;
}
