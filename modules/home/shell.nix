# Interactive shell: deliberately close to a stock oh-my-zsh setup, so
# other machines feel familiar. Temporary until the full zsh port.
{
  programs.zsh = {
    enable = true;
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "git"
        "vi-mode"
      ];
    };
  };

  # Ctrl-R history, Ctrl-T files, Alt-C cd
  programs.fzf.enable = true;
  stylix.targets.fzf.enable = true;

  # Entering a project loads its dev shell (language servers, toolchains).
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
