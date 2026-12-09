# Linux graphical session on niri: apps that need a display.
{ inputs, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  aiPkgs = inputs.llm-agents.packages.${system};
in
{
  imports = [
    inputs.zen-browser.homeModules.twilight
    ../ghostty.nix
    ./niri.nix
    ./wallpaper.nix
    ./files.nix
    ./bar.nix
    ./launcher.nix
    ./notifications.nix
    ./lock.nix
  ];

  # GTK apps take colours, fonts and the cursor from Stylix; icons from here.
  stylix.targets.gtk.enable = true;
  gtk.iconTheme = {
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
  };

  home.packages =
    (with pkgs; [
      wl-clipboard

      qpdfview
      imv
      mpv
      krita
      rnote
      texliveSmall

      spotify
      discord
      zoom
      stremio-linux-shell
    ])
    ++ (with aiPkgs; [
      chatgpt
      claude-desktop
    ])
    ++ [
      inputs.antigravity.packages.${system}.antigravity
    ];

  # Password prompts for apps that need admin rights.
  services.polkit-gnome.enable = true;

  programs.zathura.enable = true;
  stylix.targets.zathura.enable = true;
  programs.firefox.enable = true;

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    # Save/open dialogs through the portal, i.e. yazi (desktop/files.nix).
    policies.Preferences."widget.use-xdg-desktop-portal.file-picker" = {
      Value = 1;
      Status = "default";
    };
  };

  # Links these apps registered themselves before mimeapps.list was managed.
  xdg.mimeApps.defaultApplications = {
    "x-scheme-handler/codex" = "chatgpt.desktop";
    "x-scheme-handler/antigravity" = "antigravity.desktop";
    "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
  };
}
