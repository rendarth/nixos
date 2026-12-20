{
  description = "NixOS configuration for voyager (ASUS ROG NUC14SRK)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    punktfunk.url = "git+https://git.unom.io/unom/punktfunk?ref=nix-stable";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    kwepaperpicker.url = "github:theblack-don/kwepaperpicker";
    
    # recomplauncher.url = "github:elripalda/RecompLauncher";
  };

  outputs = { self, nixpkgs, nix-flatpak, punktfunk, spicetify-nix, ... }@inputs:
    let
      mkHost = hostPath:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            nix-flatpak.nixosModules.nix-flatpak
            punktfunk.nixosModules.default
            spicetify-nix.nixosModules.default
            ./configuration.nix
            hostPath
          ];
        };
    in
    {
      nixosConfigurations = {
        voyager = mkHost ./hosts/voyager;
        voyager-vm = mkHost ./hosts/voyager-vm;
      };
    };
}
