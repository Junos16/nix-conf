# tmux: the multiplexer for every host. Plugins come from nixpkgs (no TPM).
{ config, lib, pkgs, ... }:

let
  cfg = config.my.tmux;
  c = config.my.theme.colors;
  tmux = config.programs.tmux.package;
  resurrect = pkgs.tmuxPlugins.resurrect;
in
{
  options.my.tmux.server = lib.mkEnableOption ''
    a tmux server started with the user's systemd session, so sessions exist
    before you log in (e.g. over SSH) and are saved on shutdown (Linux only)
  '';

  config = lib.mkMerge [
    {
      programs.tmux = {
        enable = true;
        terminal = "tmux-256color";
        baseIndex = 1; # windows and panes start at 1
        escapeTime = 10;
        historyLimit = 10000;
        keyMode = "vi";
        mouse = true;
        focusEvents = true;
        sensibleOnTop = false;
        # Socket in /tmp, so the systemd server and every shell agree on it.
        secureSocket = false;

        plugins = with pkgs.tmuxPlugins; [
          vim-tmux-navigator
          {
            plugin = resurrect;
            extraConfig = "set -g @resurrect-capture-pane-contents 'on'";
          }
          # Keep last: continuum appends its autosave hook to status-right.
          {
            plugin = continuum;
            extraConfig = "set -g @continuum-restore 'on'";
          }
        ];

        extraConfig = ''
          # Outer terminal: truecolour, OSC 52 clipboard, image passthrough
          set -as terminal-features ",xterm-ghostty:RGB:clipboard,xterm-256color:RGB"
          set -g set-clipboard on
          set -g allow-passthrough on

          set -g detach-on-destroy off
          set -g renumber-windows on
          set -g status-interval 5
          set -ga update-environment "WAYLAND_DISPLAY SWAYSOCK"

          # Key bindings stay stock tmux, so any machine's tmux feels the same.
          # Only difference: splits and new windows keep the current directory.
          bind '"' split-window -v -c "#{pane_current_path}"
          bind % split-window -h -c "#{pane_current_path}"
          bind c new-window -c "#{pane_current_path}"

          # Mouse selection stays in copy mode instead of copying on release
          unbind -T copy-mode-vi MouseDragEnd1Pane

          # Colours: my.theme defaults, overridden by ~/.config/tmux/colors.conf
          # when the desktop generates one from the wallpaper (re-read on attach).
          set -g @c_fg "${c.fg}"
          set -g @c_accent "${c.accent}"
          set -g @c_warn "${c.warn}"
          set -g @c_muted "${c.comment}"
          set -g status-style "bg=default,fg=${c.fg}"
          set -g pane-border-style "fg=${c.border}"
          set -g pane-active-border-style "fg=${c.accent}"
          set -g message-style "bg=default,fg=${c.accent}"
          set -g mode-style "bg=${c.selection},fg=${c.fg}"
          source-file -q ~/.config/tmux/colors.conf
          set-hook -g client-attached "source-file -q ~/.config/tmux/colors.conf"

          # Status bar
          set -g status-justify centre
          set -g status-left-length 30
          set -g status-left "#{?client_prefix,#[fg=#{@c_warn}],#[fg=#{@c_accent}]}#[bold] #S "
          set -g status-right "#[fg=#{@c_muted}]#h  %H:%M "
          set -g window-status-separator ""
          set -g window-status-format "#[fg=#{@c_muted}] #I #W "
          set -g window-status-current-format "#[fg=#{@c_accent},bold] #I #W "
        '';
      };
    }

    (lib.mkIf (cfg.server && pkgs.stdenv.isLinux) {
      systemd.user.services.tmux = {
        Unit.Description = "tmux server";

        Service = {
          Type = "forking";
          # resurrect's save script shells out to tmux and coreutils.
          Environment = "PATH=${
            lib.makeBinPath (
              [ tmux ]
              ++ (with pkgs; [
                bash
                coreutils
                gawk
                gnugrep
                gnused
                procps
              ])
            )
          }";
          ExecStart = "${tmux}/bin/tmux new-session -d -s main";
          ExecStop = [
            "${resurrect}/share/tmux-plugins/resurrect/scripts/save.sh"
            "${tmux}/bin/tmux kill-server"
          ];
          KillMode = "control-group";
        };

        Install.WantedBy = [ "default.target" ];
      };
    })
  ];
}
