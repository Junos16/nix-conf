{
  description = "Junos16's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    llm-agents.url = "github:numtide/llm-agents.nix";
    antigravity.url = "github:Hy4ri/antigravity-flake";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs:
    let
      mylib = import ./lib { inherit inputs; };
      forSystems = inputs.nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    in
    {
      # Each host lives in hosts/<name>/ (default.nix + home.nix).
      nixosConfigurations = {
        iitk-lab = mylib.mkNixos { hostname = "iitk-lab"; };
      };

      # My editor anywhere Nix runs: nix run github:Junos16/nix-conf#nvim
      packages = forSystems (system: {
        nvim = mylib.mkNvim system;
      });

      # Tools for editing this repo: nix develop
      devShells = forSystems (
        system:
        let
          pkgs = inputs.nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.nixd
              pkgs.nixfmt
            ];
          };
        }
      );
    };
}
