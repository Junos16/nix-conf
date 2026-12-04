# Linux graphical session on niri: apps that need a display.
{ config, inputs, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  aiPkgs = inputs.llm-agents.packages.${system};
in
{
  imports = [
    inputs.zen-browser.homeModules.twilight
    ../ghostty.nix
    ./niri.nix
    ./matugen.nix
    ./gtk.nix
    ./bar.nix
    ./launcher.nix
    ./notifications.nix
    ./lock.nix
  ];

  home.packages =
    [ config.my.theme.font.uiPackage ]
    ++ (with pkgs; [
      wl-clipboard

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

  # Password prompts for apps that need admin rights.
  services.polkit-gnome.enable = true;

  programs.zathura.enable = true;
  programs.firefox.enable = true;

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };
}
