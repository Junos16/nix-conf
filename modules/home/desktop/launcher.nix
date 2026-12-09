# Launcher (rofi): the laptop's launcher, a wallpaper banner with a search box
# over a short list. Keyboard first: type to filter, Ctrl+j/k or arrows to move,
# Enter to run, Ctrl+Tab / Shift+Left/Right to switch between apps, windows,
# calculator and emoji. The power menu is the same launcher in dmenu mode.
{ config, lib, pkgs, ... }:

let
  inherit (config.lib.formats.rasi) mkLiteral;
  c = config.lib.stylix.colors.withHashtag;
  wallpaper = config.my.wallpaper;

  rofi = lib.getExe config.programs.rofi.finalPackage;

  powermenu = pkgs.writeShellApplication {
    name = "powermenu";
    runtimeInputs = [
      pkgs.niri
      pkgs.systemd
    ];
    text = ''
      choice=$(printf '%s\n' Lock Suspend "Log out" Reboot "Shut down" \
        | ${rofi} -dmenu -i -p "⏻") || exit 0

      case "$choice" in
        Lock) loginctl lock-session ;;
        Suspend) systemctl suspend ;;
        "Log out") niri msg action quit --skip-confirmation ;;
        Reboot) systemctl reboot ;;
        "Shut down") systemctl poweroff ;;
      esac
    '';
  };

  # Rounded "pill" used by the prompt and the search box.
  pill = {
    padding = mkLiteral "12px 16px";
    border-radius = mkLiteral "12px";
    background-color = mkLiteral "@background-alt";
    text-color = mkLiteral "inherit";
  };
in
{
  # Mod+D in niri.nix; plugins take their options on the command line.
  options.my.launcher = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    readOnly = true;
    description = "Command (argv) that opens the launcher.";
    default = [
      rofi
      "-show"
      "drun"
      # Calculator: Enter copies the result.
      "-calc-command"
      "echo -n '{result}' | ${pkgs.wl-clipboard}/bin/wl-copy"
    ];
  };

  config.home.packages = [ powermenu ];

  config.programs.rofi = {
    enable = true;
    plugins = [
      pkgs.rofi-calc
      pkgs.rofi-emoji
    ];
    terminal = lib.getExe pkgs.ghostty;
    modes = [
      "drun"
      "window"
      "calc"
      "emoji"
    ];

    extraConfig = {
      show-icons = true;
      icon-theme = config.gtk.iconTheme.name;
      drun-display-format = "{name}";
      window-format = "{c} · {t}";
      # Shown in the prompt pill: which mode you are in.
      display-drun = "";
      display-window = "";
      display-calc = "";
      display-emoji = "󰞅";
      display-dmenu = "";

      # Vim-style row movement; frees Ctrl+j/k from their default actions.
      kb-row-up = "Up,Control+k,Control+p";
      kb-row-down = "Down,Control+j,Control+n";
      kb-accept-entry = "Return,KP_Enter";
      kb-remove-to-eol = "";
    };

    theme = {
      "*" = {
        font = "${config.stylix.fonts.monospace.name} 10";
        background = mkLiteral c.base00;
        background-alt = mkLiteral c.base01;
        foreground = mkLiteral c.base05;
        selected = mkLiteral c.base02;
        active = mkLiteral c.base03;
        urgent = mkLiteral c.base08;
      };

      window = {
        location = mkLiteral "center";
        anchor = mkLiteral "center";
        width = mkLiteral "600px";
        border-radius = mkLiteral "10px";
        background-color = mkLiteral "@background";
      };

      mainbox = {
        spacing = 0;
        background-color = mkLiteral "transparent";
        children = map mkLiteral [
          "inputbar"
          "listbox"
        ];
      };

      # Banner: the wallpaper with the prompt and search box on it.
      inputbar = {
        spacing = mkLiteral "10px";
        padding = mkLiteral (if wallpaper != null then "100px 60px" else "15px");
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "@foreground";
        orientation = mkLiteral "horizontal";
        children = map mkLiteral [
          "prompt"
          "entry"
          "dummy"
        ];
      }
      // lib.optionalAttrs (wallpaper != null) {
        background-image = mkLiteral ''url("${wallpaper}", width)'';
      };

      prompt = pill // {
        padding = mkLiteral "12px 15px";
      };

      entry = pill // {
        expand = false;
        width = mkLiteral "200px";
        cursor = mkLiteral "text";
        placeholder = "Search";
        placeholder-color = mkLiteral "inherit";
      };

      dummy = {
        expand = true;
        background-color = mkLiteral "transparent";
      };

      listbox = {
        spacing = mkLiteral "15px";
        padding = mkLiteral "15px";
        background-color = mkLiteral "transparent";
        children = map mkLiteral [
          "message"
          "listview"
        ];
      };

      listview = {
        lines = 5;
        cycle = true;
        dynamic = true;
        scrollbar = false;
        fixed-height = true;
        spacing = mkLiteral "10px";
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "@foreground";
      };

      element = {
        spacing = mkLiteral "10px";
        padding = mkLiteral "6px";
        border-radius = mkLiteral "10px";
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "@foreground";
      };
      "element normal.normal" = {
        background-color = mkLiteral "inherit";
        text-color = mkLiteral "inherit";
      };
      "element normal.urgent".background-color = mkLiteral "@urgent";
      "element normal.active".background-color = mkLiteral "@active";
      "element selected.normal".background-color = mkLiteral "@selected";
      "element selected.urgent".background-color = mkLiteral "@urgent";
      "element selected.active".background-color = mkLiteral "@urgent";
      element-icon = {
        size = mkLiteral "24px";
        background-color = mkLiteral "transparent";
      };
      element-text = {
        vertical-align = mkLiteral "0.5";
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "inherit";
      };

      message.background-color = mkLiteral "transparent";
      textbox = {
        padding = mkLiteral "10px";
        border-radius = mkLiteral "10px";
        background-color = mkLiteral "@background-alt";
        text-color = mkLiteral "@foreground";
      };
    };
  };
}
