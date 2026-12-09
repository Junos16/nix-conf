# Launcher (fuzzel): one search line and a short list. The same tool runs the
# power menu, in dmenu mode.
{ config, lib, pkgs, ... }:

let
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

  stylix.targets.fuzzel.enable = true;
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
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
}
