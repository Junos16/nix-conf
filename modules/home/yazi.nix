# yazi: the file manager, keyboard only. `y` opens it and, on quit, leaves the
# shell in the directory you were in. Also the file picker and folder opener
# for GUI apps (desktop/files.nix).
{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
  };
  stylix.targets.yazi.enable = true;
}
