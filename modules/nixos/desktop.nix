# Graphical session: niri, a text login screen, and audio. Everything the user
# sees inside the session (bar, launcher, lock, theme) is home-manager's job.
{ pkgs, ... }:

{
  programs.niri.enable = true;

  # Login: plain getty on the console, no display manager. Logging in on tty1
  # starts niri (see modules/home/desktop/niri.nix); other ttys stay shells.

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
