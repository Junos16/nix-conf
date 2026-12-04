# Linux graphical session (Wayland): apps that need a display.
{ inputs, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  aiPkgs = inputs.llm-agents.packages.${system};
in
{
  imports = [
    inputs.zen-browser.homeModules.twilight
    ../ghostty.nix
    ./sway.nix
  ];

  home.packages =
    (with pkgs; [
      qpdfview
      imv
      mpv
      krita
      rnote
      texliveSmall

      spotify
      discord
      zoom
      stremio-linux-shell
    ])
    ++ (with aiPkgs; [
      chatgpt
      claude-desktop
    ])
    ++ [
      inputs.antigravity.packages.${system}.antigravity
    ];

  programs.zathura.enable = true;
  programs.firefox.enable = true;

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };
}
