# Lock screen (swaylock) and idle (swayidle). The lock shows a blurred copy
# of the wallpaper and a small ring that appears while typing. Lock with
# Mod+Ctrl+L or the power menu (both go through `loginctl lock-session`).
{ config, lib, pkgs, ... }:

let
  swaylock = "${lib.getExe pkgs.swaylock} -f";
  blurred = "${config.xdg.cacheHome}/wallpaper-blurred.jpg";
in
{
  home.packages = [ pkgs.swaylock ];

  # Blur the wallpaper once per rebuild/boot instead of on every lock.
  home.activation.lockscreenImage = lib.hm.dag.entryAfter [ "matugen" ] ''
    wallpaper=${lib.escapeShellArg (toString config.my.wallpaper)}
    if [ -f "$wallpaper" ]; then
      run mkdir -p ${dirOf blurred}
      run ${lib.getExe pkgs.imagemagick} "$wallpaper" -resize 25% -blur 0x6 -resize 400% \
        -fill black -colorize 25% ${blurred} \
        || warnEcho "could not blur the wallpaper for the lock screen"
    fi
  '';

  my.matugen.templates.swaylock = {
    target = "${config.xdg.configHome}/swaylock/config";
    template = ''
      image=${blurred}
      scaling=fill
      color={{colors.surface.default.hex_stripped}}
      font=${config.my.theme.font.ui}
      ignore-empty-password
      show-failed-attempts
      indicator-radius=72
      indicator-thickness=6

      inside-color=00000000
      inside-clear-color=00000000
      inside-ver-color=00000000
      inside-wrong-color=00000000
      line-color=00000000
      line-clear-color=00000000
      line-ver-color=00000000
      line-wrong-color=00000000
      separator-color=00000000

      ring-color={{colors.outline_variant.default.hex_stripped}}
      ring-clear-color={{colors.secondary.default.hex_stripped}}
      ring-ver-color={{colors.primary.default.hex_stripped}}
      ring-wrong-color={{colors.error.default.hex_stripped}}
      key-hl-color={{colors.primary.default.hex_stripped}}
      bs-hl-color={{colors.error.default.hex_stripped}}

      text-color={{colors.on_surface.default.hex_stripped}}
      text-clear-color={{colors.on_surface.default.hex_stripped}}
      text-ver-color={{colors.on_surface.default.hex_stripped}}
      text-wrong-color={{colors.error.default.hex_stripped}}
    '';
  };

  # Lock after 10 min, screens off after 15, lock before sleep.
  services.swayidle = {
    enable = true;
    systemdTarget = "graphical-session.target";
    timeouts = [
      {
        timeout = 600;
        command = swaylock;
      }
      {
        timeout = 900;
        command = "${lib.getExe pkgs.niri} msg action power-off-monitors";
      }
    ];
    events = {
      before-sleep = swaylock;
      lock = swaylock;
    };
  };
}
