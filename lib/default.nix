{ inputs }:

let
  inherit (inputs) nixpkgs nixpkgs-unstable home-manager;

  # Who I am: shared by every host, NixOS or not.
  user = import ../users/hriddhit.nix;
in
{
  inherit user;

  # Standalone Neovim built from modules/nixvim (same config as on hosts).
  mkNvim =
    system:
    inputs.nixvim.legacyPackages.${system}.makeNixvimWithModule {
      module = ../modules/nixvim;
    };

  # A NixOS host is hosts/<hostname>/default.nix (system) plus
  # hosts/<hostname>/home.nix (home-manager for `user`).
  mkNixos =
    {
      hostname,
      system ? "x86_64-linux",
    }:
    let
      # Passed to every NixOS and home-manager module.
      args = {
        inherit inputs user hostname;
        pkgsUnstable = import nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        };
      };
    in
    nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = args;
      modules = [
        ../hosts/${hostname}
        home-manager.nixosModules.home-manager
        {
          networking.hostName = hostname;

          home-manager = {
            useGlobalPkgs = true;
            extraSpecialArgs = args;
            # A file home-manager now manages but that already exists (written
            # by an app, or left on a fresh machine) is renamed, not a failure.
            backupFileExtension = "hm-backup";
            users.${user.name} = import ../hosts/${hostname}/home.nix;
          };
        }
      ];
    };
}
