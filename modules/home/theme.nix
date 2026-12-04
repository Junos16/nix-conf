# Palette and font for themed programs. On the desktop, colours follow the
# wallpaper at runtime (DMS -> matugen, see desktop/matugen.nix); this static
# tokyonight palette is the fallback everywhere else (servers, macOS).
{ lib, pkgs, ... }:

let
  inherit (lib) mkOption types;
in
{
  options.my.theme = {
    dynamic = mkOption {
      type = types.bool;
      default = false;
      description = "Take colours from the wallpaper at runtime (DMS/matugen).";
    };

    name = mkOption {
      type = types.str;
      default = "tokyonight-night";
      description = "Name used where a program wants a named theme.";
    };

    colors = mkOption {
      type = types.attrs;
      description = ''
        Palette. `ansi` is the 16-colour terminal palette (0-15); the other
        keys are UI roles.
      '';
      default = {
        bg = "#1a1b26";
        fg = "#c0caf5";
        selection = "#283457";
        comment = "#565f89";
        border = "#414868";
        accent = "#7aa2f7";
        warn = "#e0af68";

        ansi = [
          "#15161e" "#f7768e" "#9ece6a" "#e0af68"
          "#7aa2f7" "#bb9af7" "#7dcfff" "#a9b1d6"
          "#414868" "#ff899d" "#9fe044" "#faba4a"
          "#8db0ff" "#c7a9ff" "#a4daff" "#c0caf5"
        ];
      };
    };

    font = {
      mono = mkOption {
        type = types.str;
        default = "JetBrainsMono Nerd Font";
      };

      package = mkOption {
        type = types.package;
        default = pkgs.nerd-fonts.jetbrains-mono;
        defaultText = lib.literalExpression "pkgs.nerd-fonts.jetbrains-mono";
      };
    };
  };
}
