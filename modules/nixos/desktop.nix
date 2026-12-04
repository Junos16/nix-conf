# Graphical session: niri + DankMaterialShell, the DMS greeter, and audio.
{ config, pkgs, user, ... }:

{
  programs.niri.enable = true;

  # Bar, launcher, notifications, lock screen, idle, OSD, polkit agent,
  # wallpaper and wallpaper-based theming (matugen).
  programs.dms-shell = {
    enable = true;
    systemd.enable = true;
  };

  # Login screen in the same style: copies the user's DMS settings,
  # wallpaper and colours.
  services.displayManager.dms-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = config.users.users.${user.name}.home;
  };

  environment.systemPackages = with pkgs; [
    xwayland-satellite # X11 apps under niri
    adw-gtk3 # GTK theme DMS recolours
  ];

  fonts.packages = with pkgs; [
    inter
    material-symbols
  ];

  security.polkit.enable = true;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
}
