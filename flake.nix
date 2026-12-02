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

  outputs = { 
    self, 
    nixpkgs, 
    nixpkgs-unstable,
    home-manager, 
    zen-browser,
    llm-agents,
    antigravity
  }: {
    nixosConfigurations.iitk-lab = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      modules = [
        ./hosts/iitk-lab/configuration.nix
	
	home-manager.nixosModules.home-manager

	{
	  home-manager.useGlobalPkgs = true;

	  home-manager.users.hriddhit = {
	    imports = [
              zen-browser.homeModules.twilight

	      ./home/hriddhit/home.nix
              ./hosts/iitk-lab/home.nix
            ];
          };

          home-manager.extraSpecialArgs = {
            pkgsUnstable = import nixpkgs-unstable {
              system = "x86_64-linux";
              config.allowUnfree = true;
            };

            aiPkgs = llm-agents.packages.x86_64-linux;
            antigravityPkgs = antigravity.packages.x86_64-linux;
          };
	}
      ];
    };
  };
}
