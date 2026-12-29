{
  description = "Kary Pro Colors";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    themex = {
      url = "github:KhashayarDanesh/themeX";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, themex, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (
        system: pkgs: rec {
          default = kary-pro-colors;
          kary-pro-colors = pkgs.callPackage ./nix/kary-pro-colors.nix {
            themex = themex.packages.${system}.default;
          };
          plasma = pkgs.callPackage ./nix/plasma.nix { inherit kary-pro-colors; };
          obsidian = pkgs.callPackage ./nix/obsidian.nix { inherit kary-pro-colors; };
        }
      );

      overlays.default = final: _: {
        kary-pro-colors = final.callPackage ./nix/kary-pro-colors.nix {
          themex = themex.packages.${final.stdenv.hostPlatform.system}.default;
        };
        kary-pro-colors-plasma = final.callPackage ./nix/plasma.nix { };
        kary-pro-colors-obsidian = final.callPackage ./nix/obsidian.nix { };
      };

      devShells = forAllSystems (
        system: pkgs: {
          default = pkgs.mkShell {
            packages = [ 
              themex.packages.${system}.default 
              pkgs.nodejs_24
            ];
          };
        }
      );
    };
}
