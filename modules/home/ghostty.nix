# Terminal emulator. Deliberately plain: tabs, splits and sessions are tmux's job.
# Colours, font and opacity come from Stylix (modules/nixos/theme.nix).
{ pkgs, ... }:

{
  stylix.targets.ghostty.enable = true;

  programs.ghostty = {
    enable = true;
    # nixpkgs builds ghostty from source on Linux; macOS uses the signed app.
    package = if pkgs.stdenv.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    settings = {
      app-notifications = "no-config-reload";

      window-decoration = false;
      window-padding-x = 10;
      window-padding-y = 8;
      # Glass: niri blurs what's behind (see desktop/niri.nix).
      background-blur = true;

      cursor-style = "block";
      cursor-style-blink = true;

      mouse-hide-while-typing = true;
      confirm-close-surface = false;
    };
  };
}
