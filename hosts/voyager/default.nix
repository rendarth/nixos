# Host configuration for voyager (Apple M4 MacBook Air)
{ pkgs, inputs, ... }:

{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ../../modules/darwin/core.nix
    ../../modules/darwin/defaults.nix
    ../../modules/darwin/homebrew.nix
  ];

  # ---------------------------------------------------------------------------
  # Hostname & Platform
  # ---------------------------------------------------------------------------
  networking = {
    hostName = "voyager";
    localHostName = "voyager";
    computerName = "voyager";
  };

  nixpkgs.hostPlatform = "aarch64-darwin";

  # ---------------------------------------------------------------------------
  # Primary User
  # ---------------------------------------------------------------------------
  system.primaryUser = "pat";

  users.users.pat = {
    name = "pat";
    home = "/Users/pat";
    shell = pkgs.fish;
  };

  # ---------------------------------------------------------------------------
  # Home Manager
  # ---------------------------------------------------------------------------
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs; };
    users.pat = import ../../modules/home/darwin;
  };

  system.stateVersion = 6;
}
