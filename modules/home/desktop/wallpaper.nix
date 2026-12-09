# Wallpaper, drawn by swaybg. The image lives outside the repo and is set
# per host with my.wallpaper.
{ config, lib, pkgs, ... }:

let
  wallpaper = config.my.wallpaper;
in
{
  options.my.wallpaper = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "/home/me/Pictures/Wallpapers/forest.jpg";
    description = "Absolute path to the wallpaper image.";
  };

  config.systemd.user.services.swaybg = lib.mkIf (wallpaper != null) {
    Unit = {
      Description = "Wallpaper";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.swaybg} --mode fill --image ${wallpaper}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
