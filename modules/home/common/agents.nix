{ pkgs, ... }:

{
  home.file.".gemini/config/mcp_config.json".text = builtins.toJSON {
    mcpServers = {
      nixos =
        if pkgs.stdenv.hostPlatform.isLinux then
          {
            command = "devcontainer";
            args = [
              "exec"
              "--workspace-folder"
              "/home/pat/Projects"
              "--docker-path"
              "podman"
              "uvx"
              "mcp-nixos"
            ];
          }
        else
          {
            command = "nix";
            args = [ "run" "github:utensils/mcp-nixos" ];
          };

      quickshell = {
        command = "nix";
        args = [ "run" "github:franklinnolasco7/quickshell-mcp" ];
        disabled = false;
      };
    };
  };
}
