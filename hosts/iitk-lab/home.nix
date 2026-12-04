{ config, pkgs, ... }:

let
  iitk-net = pkgs.writeShellApplication {
    name = "iitk-net";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      gnugrep
      gnused
    ];
    bashOptions = [ "nounset" ];
    inheritPath = false;
    text = builtins.readFile ./scripts/iitk-net;
  };
in
{
  imports = [
    ../../modules/home
    ../../modules/home/desktop
  ];

  my.wallpaper = "${config.home.homeDirectory}/Pictures/Wallpapers/mima2.jpg";

  # Lab PC lingers and is reached over SSH: keep a tmux server running.
  my.tmux.server = true;

  # IITK Fortinet captive-portal keepalive.
  home.packages = [ iitk-net ];

  systemd.user.services.iitk-net = {
    Unit = {
      Description = "IITK Fortinet Internet Keepalive";
      ConditionPathExists = "%h/.config/iitk-net/credentials";
    };

    Service = {
      Type = "simple";
      ExecStart = "${iitk-net}/bin/iitk-net";
      Restart = "always";
      RestartSec = 5;
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  home.stateVersion = "26.05";
}
