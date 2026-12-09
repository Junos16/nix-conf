# Top bar: the laptop's Waybar layout, coloured from the Stylix palette.
# Keyboard-first: no click-out panels. The clock's calendar shows on hover
# (scroll: change month, right-click: month/year view, middle-click: today).
{ config, lib, pkgs, ... }:

let
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  term = lib.getExe pkgs.ghostty;
  c = config.lib.stylix.colors.withHashtag;

  # CSS colour names used below, mapped to base16 roles.
  colors = {
    surface = c.base00;
    on_surface = c.base05;
    on_surface_variant = c.base04;
    outline = c.base03;
    primary = c.base0D;
    on_primary = c.base00;
    secondary = c.base0C;
    tertiary = c.base0E;
    error = c.base08;
    on_error = c.base00;
  };
in
{
  options.my.bar.laptop = lib.mkEnableOption "battery and backlight modules";

  config = {
    home.packages = [ pkgs.nerd-fonts.iosevka ];

    programs.waybar = {
      enable = true;
      systemd.enable = true;

      settings.main = {
        layer = "top";
        position = "top";
        margin-top = 6;
        margin-left = 10;
        margin-right = 10;
        spacing = 0;
        reload_style_on_change = true;

        modules-left = [ "niri/workspaces" ];
        modules-center = [ "mpris" ];
        modules-right = [
          "cpu"
          "memory"
          "pulseaudio"
          "pulseaudio#microphone"
          "network"
        ]
        ++ lib.optionals config.my.bar.laptop [
          "backlight"
          "battery"
        ]
        ++ [
          "clock"
          "tray"
        ];

        "niri/workspaces".format = "{index}";

        mpris = {
          format = "{player_icon} {artist} - {title}";
          format-paused = "{status_icon} {artist} - {title}";
          player-icons.default = "▶";
          status-icons.paused = "⏸";
          max-length = 60;
          ignored-players = [
            "firefox"
            "zen"
          ];
        };

        cpu = {
          interval = 15;
          format = "󰘚  {usage}%";
        };

        memory = {
          interval = 15;
          format = "󰍛  {percentage}%";
        };

        pulseaudio = {
          format = "{icon}  {volume}%";
          format-muted = "󰖁  muted";
          format-icons = {
            headphone = "󰋋";
            default = [
              "󰕿"
              "󰖀"
              "󰕾"
            ];
          };
          scroll-step = 5;
          tooltip = false;
          on-click = "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle";
          on-click-right = "${term} -e ${lib.getExe pkgs.pulsemixer}";
        };

        "pulseaudio#microphone" = {
          format = "{format_source}";
          format-source = "󰍬  {volume}%";
          format-source-muted = "󰍭  muted";
          tooltip = false;
          on-click = "${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          on-scroll-up = "${wpctl} set-volume @DEFAULT_AUDIO_SOURCE@ 5%+";
          on-scroll-down = "${wpctl} set-volume @DEFAULT_AUDIO_SOURCE@ 5%-";
        };

        network = {
          interval = 5;
          format-wifi = "󰖩  {signalStrength}%";
          format-ethernet = "󰈀  {ipaddr}";
          format-disconnected = "󰖪  offline";
          tooltip-format = "{ifname} via {gwaddr}";
          tooltip-format-wifi = "{essid} ({signalStrength}%)";
        };

        backlight = {
          format = "󰃟  {percent}%";
          on-scroll-up = "${lib.getExe pkgs.brightnessctl} set 1%+";
          on-scroll-down = "${lib.getExe pkgs.brightnessctl} set 1%-";
        };

        battery = {
          interval = 30;
          states = {
            warning = 30;
            critical = 15;
          };
          format = "{icon}  {capacity}%";
          format-charging = "󰂄  {capacity}%";
          format-plugged = "󰚥  {capacity}%";
          format-icons = [
            "󰁺"
            "󰁼"
            "󰁾"
            "󰂀"
            "󰁹"
          ];
        };

        clock = {
          format = "󰃰  {:%a %d %b  %H:%M}";
          tooltip-format = "<tt>{calendar}</tt>";
          calendar = {
            mode = "month";
            mode-mon-col = 3;
            weeks-pos = "right";
            on-scroll = 1;
            format = {
              months = "<b>{}</b>";
              weekdays = "<b>{}</b>";
              weeks = "<span alpha='45%'>W{}</span>";
              today = "<b><u>{}</u></b>";
            };
          };
          actions = {
            on-click-right = "mode";
            on-click-middle = "shift_reset";
            on-scroll-up = "shift_up";
            on-scroll-down = "shift_down";
          };
        };

        tray = {
          icon-size = 16;
          spacing = 8;
        };
      };

      style = ''
        ${lib.concatStrings (lib.mapAttrsToList (name: hex: "@define-color ${name} ${hex};\n") colors)}

        * {
          font-family: "Iosevka Nerd Font", monospace;
          font-size: 12px;
          font-weight: 600;
          border: none;
          border-radius: 0;
          min-height: 0;
        }

        window#waybar {
          background: transparent;
        }

        tooltip {
          background: alpha(@surface, 0.92);
          border: 1px solid alpha(@outline, 0.6);
          border-radius: 10px;
        }

        tooltip label {
          color: @on_surface;
        }

        /* Floating translucent pills */
        #workspaces,
        #mpris,
        #cpu,
        #memory,
        #pulseaudio,
        #network,
        #backlight,
        #battery,
        #clock,
        #tray {
          background: alpha(@surface, 0.6);
          color: @on_surface;
          padding: 3px 10px;
          margin: 4px 3px;
          border-radius: 10px;
        }

        #workspaces {
          padding: 3px 4px;
        }

        #workspaces button {
          padding: 0 8px;
          margin: 0 1px;
          color: @on_surface_variant;
          background: transparent;
          border-radius: 8px;
          box-shadow: none;
          text-shadow: none;
        }

        #workspaces button.active {
          background: @primary;
          color: @on_primary;
        }

        #workspaces button.urgent {
          background: @error;
          color: @on_error;
        }

        #workspaces button:hover {
          background: alpha(@primary, 0.25);
        }

        #clock { color: @primary; }
        #cpu, #memory, #network { color: @secondary; }
        #pulseaudio { color: @primary; }
        #pulseaudio.microphone, #backlight { color: @tertiary; }
        #battery { color: @tertiary; }
        #battery.warning, #battery.critical:not(.charging) { color: @error; }
        #pulseaudio.muted, #pulseaudio.microphone.source-muted { color: @outline; }
        #mpris.paused { color: @on_surface_variant; }
        #network.disconnected { color: @outline; }
      '';
    };
  };
}
