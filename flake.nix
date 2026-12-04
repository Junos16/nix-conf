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

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs:
    let
      mylib = import ./lib { inherit inputs; };
    in
    {
      # Each host lives in hosts/<name>/ (default.nix + home.nix).
      nixosConfigurations = {
        iitk-lab = mylib.mkNixos { hostname = "iitk-lab"; };
      };
    };
}
