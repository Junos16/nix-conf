# Launcher (fuzzel): one search line and a short list. The same tool runs the
# power menu, in dmenu mode.
{ config, lib, pkgs, ... }:

let
  configHome = config.xdg.configHome;

  powermenu = pkgs.writeShellApplication {
    name = "powermenu";
    runtimeInputs = [
      pkgs.fuzzel
      pkgs.niri
      pkgs.systemd
    ];
    text = ''
      choice=$(printf '%s\n' Lock Suspend "Log out" Reboot "Shut down" \
        | fuzzel --dmenu --prompt "power ❯ " --lines 5 --width 24) || exit 0

      case "$choice" in
        Lock) loginctl lock-session ;;
        Suspend) systemctl suspend ;;
        "Log out") niri msg action quit --skip-confirmation ;;
        Reboot) systemctl reboot ;;
        "Shut down") systemctl poweroff ;;
      esac
    '';
  };
in
{
  home.packages = [ powermenu ];

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        include = "${configHome}/fuzzel/colors.ini";
        font = "${config.my.theme.font.ui}:size=12";
        terminal = "${lib.getExe pkgs.ghostty} -e";
        icon-theme = config.gtk.iconTheme.name;
        prompt = ''"❯ "'';
        layer = "overlay";
        lines = 8;
        width = 40;
        horizontal-pad = 16;
        vertical-pad = 12;
        inner-pad = 8;
      };
      border = {
        width = 1;
        radius = 12;
      };
    };
  };

  my.matugen.templates.fuzzel = {
    target = "${configHome}/fuzzel/colors.ini";
    template = ''
      [colors]
      background={{colors.surface.default.hex_stripped}}b3
      text={{colors.on_surface.default.hex_stripped}}ff
      prompt={{colors.primary.default.hex_stripped}}ff
      placeholder={{colors.outline.default.hex_stripped}}ff
      input={{colors.on_surface.default.hex_stripped}}ff
      match={{colors.primary.default.hex_stripped}}ff
      selection={{colors.secondary_container.default.hex_stripped}}ff
      selection-text={{colors.on_secondary_container.default.hex_stripped}}ff
      selection-match={{colors.primary.default.hex_stripped}}ff
      border={{colors.primary.default.hex_stripped}}80
    '';
  };
}
