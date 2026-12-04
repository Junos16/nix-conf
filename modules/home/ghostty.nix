# Terminal emulator. Deliberately plain: tabs, splits and sessions are tmux's job.
{ config, lib, pkgs, ... }:

let
  theme = config.my.theme;
  c = theme.colors;
in
{
  home.packages = [ theme.font.package ];
  fonts.fontconfig.enable = true;

  programs.ghostty = {
    enable = true;
    # nixpkgs builds ghostty from source on Linux; macOS uses the signed app.
    package = if pkgs.stdenv.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    themes.${theme.name} = {
      palette = lib.imap0 (i: color: "${toString i}=${color}") c.ansi;
      background = c.bg;
      foreground = c.fg;
      cursor-color = c.fg;
      selection-background = c.selection;
      selection-foreground = c.fg;
    };

    settings = {
      # "matugen" is generated from the wallpaper (desktop/matugen.nix).
      theme = if theme.dynamic then "matugen" else theme.name;
      app-notifications = "no-config-reload";

      font-family = theme.font.mono;
      font-size = 10;

      window-decoration = false;
      window-padding-x = 10;
      window-padding-y = 8;
      # Glass: niri blurs what's behind (see desktop/niri.nix).
      background-opacity = 0.8;
      background-blur = true;

      cursor-style = "block";
      cursor-style-blink = true;

      mouse-hide-while-typing = true;
      confirm-close-surface = false;
    };
  };
}
