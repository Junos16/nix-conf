# niri: scrollable-tiling compositor, configured entirely from here.
{ config, lib, ... }:

let
  cfg = config.my.niri;

  dms = args: ''spawn "dms" "ipc" "call" ${lib.concatMapStringsSep " " (a: ''"${a}"'') args};'';

  workspaceBinds = lib.concatMapStrings (
    i:
    let
      n = toString i;
    in
    "    Mod+${n} { focus-workspace ${n}; }\n"
    + "    Mod+Shift+${n} { move-column-to-workspace ${n}; }\n"
  ) (lib.range 1 9);
in
{
  options.my.niri.keyboard = {
    layout = lib.mkOption {
      type = lib.types.str;
      default = "us";
    };
    options = lib.mkOption {
      type = lib.types.str;
      default = "caps:escape";
    };
  };

  config.my.matugen.templates.niri = {
    target = "${config.xdg.configHome}/niri/colors.kdl";
    template = ''
      layout {
          focus-ring {
              active-color "{{colors.primary.default.hex}}"
              inactive-color "{{colors.outline_variant.default.hex}}"
          }
      }
    '';
  };

  config.xdg.configFile."niri/config.kdl".text = ''
    // Managed by home-manager: modules/home/desktop/niri.nix

    input {
        keyboard {
            xkb {
                layout "${cfg.keyboard.layout}"
                options "${cfg.keyboard.options}"
            }
            numlock
        }
        touchpad {
            tap
            natural-scroll
            drag-lock
        }
        focus-follows-mouse max-scroll-amount="0%"
    }

    layout {
        gaps 8
        center-focused-column "never"
        default-column-width { proportion 0.5; }
        preset-column-widths {
            proportion 0.33333
            proportion 0.5
            proportion 0.66667
        }
        focus-ring {
            width 2
            active-color "#7aa2f7"
            inactive-color "#414868"
        }
        border { off; }
        shadow {
            on
            softness 30
            spread 4
            offset x=0 y=6
            color "#00000070"
        }
    }

    // Focus ring colours from the wallpaper (template below).
    include optional=true "colors.kdl"

    cursor {
        xcursor-theme "${config.home.pointerCursor.name}"
        xcursor-size ${toString config.home.pointerCursor.size}
    }

    prefer-no-csd
    screenshot-path "~/Pictures/Screenshots/%Y-%m-%d_%H-%M-%S.png"
    hotkey-overlay { skip-at-startup; }

    environment {
        ELECTRON_OZONE_PLATFORM_HINT "auto"
    }

    // Glass: rounded windows, blur behind translucent terminals.
    window-rule {
        geometry-corner-radius 10
        clip-to-geometry true
    }

    window-rule {
        match app-id="^com.mitchellh.ghostty$"
        background-effect {
            blur true
        }
    }

    window-rule {
        match title="(?i)^picture[- ]in[- ]picture$"
        open-floating true
        default-floating-position x=24 y=24 relative-to="bottom-right"
    }

    window-rule {
        match app-id="^zen" title="^(Save File|Enter name of file to save to.*)$"
        open-floating true
    }

    // Show the wallpaper behind the overview.
    layer-rule {
        match namespace="^wallpaper$"
        place-within-backdrop true
    }

    binds {
        Mod+Shift+Slash { show-hotkey-overlay; }

        Mod+Return hotkey-overlay-title="Terminal" { spawn "ghostty"; }
        Mod+D hotkey-overlay-title="Launcher" { ${dms [ "spotlight" "toggle" ]} }
        Mod+N hotkey-overlay-title="Notifications" { ${dms [ "notifications" "toggle" ]} }
        Mod+X hotkey-overlay-title="Power menu" { ${dms [ "powermenu" "toggle" ]} }
        Mod+Ctrl+L hotkey-overlay-title="Lock" { ${dms [ "lock" "lock" ]} }

        Mod+Q repeat=false { close-window; }
        Mod+Shift+E { quit; }

        Mod+H { focus-column-left; }
        Mod+L { focus-column-right; }
        Mod+J { focus-window-down; }
        Mod+K { focus-window-up; }
        Mod+Shift+H { move-column-left; }
        Mod+Shift+L { move-column-right; }
        Mod+Shift+J { move-window-down; }
        Mod+Shift+K { move-window-up; }

    ${workspaceBinds}
        Mod+WheelScrollDown cooldown-ms=150 { focus-workspace-down; }
        Mod+WheelScrollUp cooldown-ms=150 { focus-workspace-up; }

        Mod+O repeat=false { toggle-overview; }
        Mod+F { fullscreen-window; }
        Mod+M { maximize-column; }
        Mod+Shift+F { toggle-window-floating; }
        Mod+R { switch-preset-column-width; }
        Mod+C { center-column; }
        Mod+Minus { set-column-width "-10%"; }
        Mod+Equal { set-column-width "+10%"; }
        Mod+Comma { consume-window-into-column; }
        Mod+Period { expel-window-from-column; }

        Print { screenshot; }
        Mod+Shift+S { screenshot; }
        Shift+Print { screenshot-screen; }
        Mod+S { screenshot-screen; }

        XF86AudioRaiseVolume allow-when-locked=true { ${dms [ "audio" "increment" "5" ]} }
        XF86AudioLowerVolume allow-when-locked=true { ${dms [ "audio" "decrement" "5" ]} }
        XF86AudioMute allow-when-locked=true { ${dms [ "audio" "mute" ]} }
        XF86AudioMicMute allow-when-locked=true { ${dms [ "audio" "micmute" ]} }
        XF86AudioPlay allow-when-locked=true { ${dms [ "mpris" "playPause" ]} }
        XF86AudioNext allow-when-locked=true { ${dms [ "mpris" "next" ]} }
        XF86AudioPrev allow-when-locked=true { ${dms [ "mpris" "previous" ]} }
        XF86MonBrightnessUp allow-when-locked=true { ${dms [ "brightness" "increment" "5" "" ]} }
        XF86MonBrightnessDown allow-when-locked=true { ${dms [ "brightness" "decrement" "5" "" ]} }

        Mod+Escape allow-inhibiting=false { toggle-keyboard-shortcuts-inhibit; }
    }
  '';
}
