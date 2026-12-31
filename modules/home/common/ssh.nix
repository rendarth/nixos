{ ... }:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks = {
      "voyager" = {
        hostname = "10.10.1.237";
        user = "pat";
        identityFile = "~/.ssh/id_ed25519";
      };
      "risa" = {
        hostname = "10.10.1.66";
        user = "root";
        identityFile = "~/.ssh/id_ed25519";
      };
    };
  };
}
