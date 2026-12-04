# GTK apps and the cursor. adw-gtk3 (and libadwaita on GTK 4) take their
# colours from @define-color names, which matugen fills from the wallpaper.
{ config, lib, pkgs, ... }:

let
  dark = config.my.theme.mode == "dark";
  configHome = config.xdg.configHome;

  colors = ''
    @define-color accent_color {{colors.primary.default.hex}};
    @define-color accent_bg_color {{colors.primary.default.hex}};
    @define-color accent_fg_color {{colors.on_primary.default.hex}};
    @define-color destructive_color {{colors.error.default.hex}};
    @define-color window_bg_color {{colors.surface.default.hex}};
    @define-color window_fg_color {{colors.on_surface.default.hex}};
    @define-color view_bg_color {{colors.surface.default.hex}};
    @define-color view_fg_color {{colors.on_surface.default.hex}};
    @define-color headerbar_bg_color {{colors.surface_container.default.hex}};
    @define-color headerbar_fg_color {{colors.on_surface.default.hex}};
    @define-color sidebar_bg_color {{colors.surface_container_low.default.hex}};
    @define-color sidebar_fg_color {{colors.on_surface.default.hex}};
    @define-color card_bg_color {{colors.surface_container_low.default.hex}};
    @define-color card_fg_color {{colors.on_surface.default.hex}};
    @define-color popover_bg_color {{colors.surface_container.default.hex}};
    @define-color popover_fg_color {{colors.on_surface.default.hex}};
    @define-color dialog_bg_color {{colors.surface_container.default.hex}};
    @define-color dialog_fg_color {{colors.on_surface.default.hex}};
  '';
in
{
  home.pointerCursor = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    gtk.enable = true;
  };

  gtk = {
    enable = true;
    theme = {
      name = if dark then "adw-gtk3-dark" else "adw-gtk3";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    gtk3.extraCss = ''@import url("file://${configHome}/gtk-3.0/colors.css");'';
    gtk4.extraCss = ''@import url("file://${configHome}/gtk-4.0/colors.css");'';
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme =
    if dark then "prefer-dark" else "prefer-light";

  my.matugen.templates = {
    gtk3 = {
      target = "${configHome}/gtk-3.0/colors.css";
      template = colors;
    };
    gtk4 = {
      target = "${configHome}/gtk-4.0/colors.css";
      template = colors;
    };
  };
}
