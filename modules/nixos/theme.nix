# One palette and set of fonts for every program (Stylix): Tokyo Night, dark.
# Programs opt in next to their own config (stylix.targets.<name>.enable);
# programs styled by hand read the palette from config.lib.stylix.colors.
{ inputs, pkgs, ... }:

{
  imports = [ inputs.stylix.nixosModules.stylix ];

  stylix = {
    enable = true;
    # Tokyo Night (night), with each colour in its base16 role. The upstream
    # tokyo-night-dark scheme puts the foreground in base08 (red) and cyan in
    # base0D (blue), so it is spelled out here instead.
    base16Scheme = {
      base00 = "1a1b26"; # background
      base01 = "1f2335"; # raised surfaces, status bars
      base02 = "283457"; # selection
      base03 = "565f89"; # comments, muted text
      base04 = "a9b1d6"; # dim foreground
      base05 = "c0caf5"; # foreground
      base06 = "c0caf5";
      base07 = "c8d3f5";
      base08 = "f7768e"; # red
      base09 = "ff9e64"; # orange
      base0A = "e0af68"; # yellow
      base0B = "9ece6a"; # green
      base0C = "7dcfff"; # cyan
      base0D = "7aa2f7"; # blue (accent)
      base0E = "bb9af7"; # magenta
      base0F = "db4b4b"; # dark red
    };
    polarity = "dark";

    # Theme only what is listed, not everything Stylix knows (KDE, Blender, ...).
    # Home-manager users inherit this.
    autoEnable = false;
    targets = {
      console.enable = true; # tty colours
      font-packages.enable = true;
      fontconfig.enable = true;
    };

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      sansSerif = {
        package = pkgs.noto-fonts;
        name = "Noto Sans";
      };
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      sizes = {
        terminal = 10;
        desktop = 10;
        popups = 10;
        applications = 11;
      };
    };

    cursor = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
    };

    opacity.terminal = 0.8;
  };
}
