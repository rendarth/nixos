{ ... }:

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
        description = "Commit and push /etc/nixos";
        body = "_push_repo /etc/nixos";
      };

      pushdots = {
        description = "Commit and push ~/dotfiles";
        body = "_push_repo $HOME/dotfiles";
      };
    };
  };

  programs.starship.enable = true;
}
