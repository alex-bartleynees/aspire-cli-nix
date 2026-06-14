# flake.nix
{
  description = "Aspire CLI";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = self.packages.${system}.aspire-cli;
          aspire-cli = pkgs.callPackage ./package.nix { };
        }
      );

      # Convenience: nix run .# -- --help
      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.aspire-cli}/bin/aspire";
        };
      });
    };
}
