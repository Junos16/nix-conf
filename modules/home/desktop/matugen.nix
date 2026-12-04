# Wallpaper and wallpaper-driven colours.
#
# The wallpaper is set per host (my.wallpaper). On every rebuild and boot,
# home-manager runs matugen on it and renders every template registered in
# my.matugen.templates; each themed program declares its own template next to
# its config. Without a wallpaper, colours come from a fixed accent instead.
{ config, lib, pkgs, ... }:

let
  inherit (lib) mkOption types;
  cfg = config.my;
  configHome = config.xdg.configHome;
  templates = lib.attrValues cfg.matugen.templates;

  # Named hues (from the fallback palette), harmonized towards the wallpaper:
  # templates can use {{colors.red.default.hex}} etc. and keep their meaning.
  ansi = cfg.theme.colors.ansi;
  hues = {
    red = builtins.elemAt ansi 1;
    green = builtins.elemAt ansi 2;
    yellow = builtins.elemAt ansi 3;
    blue = builtins.elemAt ansi 4;
    magenta = builtins.elemAt ansi 5;
    cyan = builtins.elemAt ansi 6;
  };

  matugenConfig = (pkgs.formats.toml { }).generate "matugen.toml" {
    config.custom_colors = hues;
    templates = lib.mapAttrs (name: t: {
      input_path = "${pkgs.writeText "matugen-${name}" t.template}";
      output_path = t.target;
    }) cfg.matugen.templates;
  };

  outputDirs = lib.unique (map (t: dirOf t.target) templates);
  reloads = lib.concatMapStringsSep "\n" (t: "${t.reload} || true") (
    lib.filter (t: t.reload != null) templates
  );
in
{
  options.my = {
    wallpaper = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "/home/me/Pictures/Wallpapers/forest.jpg";
      description = "Absolute path to the wallpaper (kept outside this repo).";
    };

    theme.mode = mkOption {
      type = types.enum [
        "dark"
        "light"
      ];
      default = "dark";
    };

    theme.scheme = mkOption {
      type = types.str;
      default = "scheme-fidelity";
      description = "matugen scheme; fidelity stays closest to the wallpaper's own colours.";
    };

    theme.fallbackAccent = mkOption {
      type = types.str;
      default = cfg.theme.colors.accent;
      defaultText = lib.literalExpression "config.my.theme.colors.accent";
      description = "Accent to generate colours from when no wallpaper is set.";
    };

    matugen.templates = mkOption {
      default = { };
      description = "matugen templates: rendered on activation from the wallpaper.";
      type = types.attrsOf (
        types.submodule {
          options = {
            template = mkOption { type = types.lines; };
            target = mkOption { type = types.str; };
            reload = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Command run after rendering, e.g. to make a running program re-read it.";
            };
          };
        }
      );
    };
  };

  config = {
    my.theme.dynamic = true;

    home.activation.matugen = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      wallpaper=${lib.escapeShellArg (toString cfg.wallpaper)}
      if [ -f "$wallpaper" ]; then
        source=(image "$wallpaper")
      else
        warnEcho "my.wallpaper ($wallpaper) not found; using the fallback accent"
        source=(color hex ${lib.escapeShellArg cfg.theme.fallbackAccent})
      fi

      matugen() {
        run ${lib.getExe pkgs.matugen} "''${source[@]}" \
          --config ${matugenConfig} \
          --mode ${cfg.theme.mode} \
          --type ${cfg.theme.scheme} \
          "$@" </dev/null
      }

      run mkdir -p ${lib.escapeShellArgs outputDirs}
      # Newer matugen asks which colour to use when an image has several;
      # pick the first one, and fall back for versions without the flag.
      if matugen --source-color-index 0 || matugen; then
        export DBUS_SESSION_BUS_ADDRESS="''${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
        ${reloads}
      else
        warnEcho "matugen failed; keeping the previous colours"
      fi
    '';

    # Wallpaper
    systemd.user.services.swaybg = lib.mkIf (cfg.wallpaper != null) {
      Unit = {
        Description = "Wallpaper";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${lib.getExe pkgs.swaybg} --mode fill --image ${cfg.wallpaper}";
        Restart = "on-failure";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };

    # Terminal: everything follows the wallpaper; the 16 ANSI colours use the
    # harmonized hues, so red is still red, just tinted towards the wallpaper.
    my.matugen.templates.ghostty = {
      target = "${configHome}/ghostty/themes/matugen";
      template =
        let
          names = [ "red" "green" "yellow" "blue" "magenta" "cyan" ];
          palette = lib.concatImapStrings (
            i: name:
            "palette = ${toString i}={{colors.${name}.default.hex}}\n"
            + "palette = ${toString (i + 8)}={{colors.${name}.default.hex}}\n"
          ) names;
        in
        ''
          background = {{colors.surface.default.hex}}
          foreground = {{colors.on_surface.default.hex}}
          cursor-color = {{colors.primary.default.hex}}
          cursor-text = {{colors.on_primary.default.hex}}
          selection-background = {{colors.secondary_container.default.hex}}
          selection-foreground = {{colors.on_secondary_container.default.hex}}
          palette = 0={{colors.surface_container_high.default.hex}}
          palette = 7={{colors.on_surface_variant.default.hex}}
          palette = 8={{colors.outline.default.hex}}
          palette = 15={{colors.on_surface.default.hex}}
        ''
        + palette;
    };

    my.matugen.templates.tmux = {
      target = "${configHome}/tmux/colors.conf";
      template = builtins.readFile ./matugen/tmux.conf;
      reload = "${lib.getExe config.programs.tmux.package} source-file -q ${configHome}/tmux/colors.conf 2>/dev/null";
    };

    # Neovim watches this file and re-applies it live.
    my.matugen.templates.nvim = {
      target = "${config.xdg.cacheHome}/matugen/nvim-palette.lua";
      template = builtins.readFile ./matugen/nvim-palette.lua;
    };
  };
}
