# Graphical session: niri, a text login screen, and audio. Everything the user
# sees inside the session (bar, launcher, lock, theme) is home-manager's job.
{ lib, pkgs, ... }:

{
  programs.niri.enable = true;

  # Login: tuigreet on the console. Keyboard only; Enter starts niri.
  services.greetd = {
    enable = true;
    settings.default_session = {
      user = "greeter";
      command = lib.concatStringsSep " " [
        (lib.getExe pkgs.tuigreet)
        "--time"
        "--remember"
        "--asterisks"
        "--cmd niri-session"
        "--theme 'border=blue;title=blue;prompt=blue;input=white;time=darkgray;action=darkgray;button=blue'"
      ];
    };
  };

  # Keep boot and service messages from drawing over the greeter.
  systemd.services.greetd.serviceConfig = {
    Type = "idle";
    StandardError = "journal";
  };

  environment.systemPackages = [ pkgs.xwayland-satellite ]; # X11 apps under niri

  programs.dconf.enable = true; # GTK settings (dark mode)
  security.pam.services.swaylock = { }; # lets swaylock check the password
  security.polkit.enable = true;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
}
