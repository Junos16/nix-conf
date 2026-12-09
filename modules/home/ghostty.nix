# Terminal emulator. Deliberately plain: tabs, splits and sessions are tmux's job.
# Looks like the laptop's kitty: Tokyo Night Night, JetBrains Mono 9.5,
# translucent (niri blurs the wallpaper behind it, see desktop/niri.nix).
{ config, pkgs, ... }:

{
  programs.ghostty = {
    enable = true;
    # nixpkgs builds ghostty from source on Linux; macOS uses the signed app.
    package = if pkgs.stdenv.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    settings = {
      # Ghostty's bundled copy of the Tokyo Night theme: the same palette as
      # Stylix's, plus the distinct bright colours base16 can't express.
      theme = "TokyoNight Night";
      font-family = config.stylix.fonts.monospace.name;
      font-size = 9.5;
      background-opacity = config.stylix.opacity.terminal;
      background-blur = true;

      window-decoration = false;
      window-padding-x = 10;
      window-padding-y = 8;

      cursor-style = "block";
      cursor-style-blink = true;

      # Over SSH, install Ghostty's terminfo on the server (or fall back to
      # xterm-256color), so TUIs like nvtop work there.
      shell-integration-features = "ssh-terminfo,ssh-env";

      mouse-hide-while-typing = true;
      confirm-close-surface = false;
      app-notifications = "no-config-reload";
    };
  };
}
