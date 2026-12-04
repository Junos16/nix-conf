# Neovim config (a nixvim module). Used by home-manager and by the
# standalone `nvim` package, so nothing here may depend on home-manager.
{
  imports = [
    ./options.nix
    ./ui.nix
    ./coding.nix
    ./writing.nix
  ];
}
