# Neovim via nixvim. The editor config itself lives in modules/nixvim so
# the same config also builds as a standalone package (packages.<system>.nvim).
{ inputs, ... }:

{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    imports = [ ../nixvim ];
  };
}
