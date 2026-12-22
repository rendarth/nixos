{
  description = "NixOS configuration for spear-of-hope (ASUS ROG NUC14SRK)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    punktfunk.url = "git+https://git.unom.io/unom/punktfunk?ref=nix-stable";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    kwepaperpicker.url = "github:theblack-don/kwepaperpicker";

    # recomplauncher.url = "github:elripalda/RecompLauncher";
  };

  outputs = { nixpkgs, ... }@inputs: {
    nixosConfigurations.spear-of-hope = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./hosts/spear-of-hope
      ];
    };
  };
}
