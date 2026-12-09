# Files from GUI apps go through yazi as well: save/open dialogs (the
# termfilechooser portal, enabled in modules/nixos/desktop.nix) and "open
# folder" (inode/directory). Both open yazi in a floating Ghostty window.
{ config, lib, pkgs, ... }:

let
  chooser = pkgs.xdg-desktop-portal-termfilechooser;
  ghostty = lib.getExe config.programs.ghostty.package;
in
{
  xdg.configFile."xdg-desktop-portal-termfilechooser/config".text = lib.generators.toINI { } {
    filechooser = {
      # Upstream's adapter: starts yazi in chooser mode and hands back the pick.
      cmd = "${chooser}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh";
      default_dir = "${config.home.homeDirectory}/Downloads";
      # The title is what niri matches to float the window (desktop/niri.nix).
      env = "TERMCMD=${ghostty} --title=termfilechooser -e";
    };
  };

  # Default applications (what yazi, the browser's downloads etc. open with).
  # Managed here, so apps can no longer add to it.
  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      {
        "inode/directory" = "yazi.desktop";
        "application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
        # The browser module claims these as well; text opens in Neovim.
        "text/plain" = lib.mkForce "nvim.desktop";
        "application/json" = lib.mkForce "nvim.desktop";
      }
      # Explicit, since Krita claims images too.
      // lib.genAttrs [
        "image/png"
        "image/jpeg"
        "image/gif"
        "image/webp"
        "image/svg+xml"
        "image/bmp"
        "image/tiff"
        "image/avif"
      ] (_: "imv.desktop");
  };
}
