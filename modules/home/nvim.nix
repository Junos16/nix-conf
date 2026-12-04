# Neovim via nixvim. The editor config itself lives in modules/nixvim so
# the same config also builds as a standalone package (packages.<system>.nvim).
{ inputs, ... }:

{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    # Use the system's nixpkgs on purpose (flake input follows ours).
    nixpkgs.source = inputs.nixpkgs;
    imports = [ ../nixvim ];
  };
}
