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

  # Save/open dialogs run yazi in a terminal instead of the GTK dialog
  # (termfilechooser portal; its settings are in home/desktop/files.nix).
  xdg.portal = {
    extraPortals = [ pkgs.xdg-desktop-portal-termfilechooser ];
    # niri's own portal choices, with the file chooser swapped.
    config.niri = {
      default = [
        "gnome"
        "gtk"
      ];
      "org.freedesktop.impl.portal.Access" = [ "gtk" ];
      "org.freedesktop.impl.portal.Notification" = [ "gtk" ];
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
    };
  };

  # Opening a terminal program from a GUI app (yazi for a folder) uses Ghostty.
  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };
}
