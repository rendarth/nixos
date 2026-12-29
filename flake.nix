{
  description = "Unified Nix flake for spear-of-hope (NixOS) and voyager (nix-darwin)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    kwepaperpicker.url = "github:theblack-don/kwepaperpicker";

    # recomplauncher.url = "github:elripalda/RecompLauncher";
  };

  outputs = { nixpkgs, nix-darwin, ... }@inputs: {
    nixosConfigurations.spear-of-hope = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/spear-of-hope
      ];
    };

    darwinConfigurations.voyager = nix-darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/voyager
      ];
    };
  };
}
