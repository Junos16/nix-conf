# Notifications (mako): small boxes in the top-right corner. The whole config
# is a matugen template so colours follow the wallpaper.
{ config, lib, pkgs, ... }:

{
  home.packages = [ pkgs.mako ]; # makoctl

  systemd.user.services.mako = {
    Unit = {
      Description = "Notification daemon";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      Type = "dbus";
      BusName = "org.freedesktop.Notifications";
      ExecStart = lib.getExe pkgs.mako;
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  my.matugen.templates.mako = {
    target = "${config.xdg.configHome}/mako/config";
    reload = "${pkgs.mako}/bin/makoctl reload";
    template = ''
      font=${config.my.theme.font.ui} 10
      anchor=top-right
      margin=10
      padding=10
      width=320
      border-size=1
      border-radius=10
      default-timeout=5000
      max-visible=5
      background-color={{colors.surface.default.hex}}b3
      text-color={{colors.on_surface.default.hex}}
      border-color={{colors.primary.default.hex}}
      progress-color=over {{colors.primary_container.default.hex}}

      [urgency=critical]
      border-color={{colors.error.default.hex}}
      default-timeout=0
    '';
  };
}
