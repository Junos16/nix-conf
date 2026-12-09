# Lock screen (swaylock) and idle (swayidle). The lock is a plain background
# with a small ring that appears while typing. Lock with Mod+Ctrl+L or the
# power menu (both go through `loginctl lock-session`).
{ lib, pkgs, ... }:

let
  swaylock = "${lib.getExe pkgs.swaylock} -f";
in
{
  # Colours and font come from Stylix.
  stylix.targets.swaylock.enable = true;
  programs.swaylock = {
    enable = true;
    settings = {
      ignore-empty-password = true;
      show-failed-attempts = true;
      indicator-radius = 72;
      indicator-thickness = 6;
    };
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
