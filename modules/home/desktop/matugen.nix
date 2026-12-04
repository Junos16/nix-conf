# Wallpaper-driven colours. DMS runs matugen whenever the wallpaper or theme
# changes; besides its built-in outputs (DMS, niri, GTK, Qt, Ghostty) it also
# renders the user templates registered here, for tmux and Neovim.
{ config, ... }:

let
  configHome = config.xdg.configHome;
  cacheHome = config.xdg.cacheHome;
  templates = "${configHome}/matugen/templates";
in
{
  my.theme.dynamic = true;

  xdg.configFile = {
    "matugen/templates/tmux.conf".source = ./matugen/tmux.conf;
    "matugen/templates/nvim-palette.lua".source = ./matugen/nvim-palette.lua;

    "matugen/config.toml".text = ''
      [config]

      [templates.tmux]
      input_path = '${templates}/tmux.conf'
      output_path = '${configHome}/tmux/colors.conf'
      post_hook = 'tmux source-file -q ${configHome}/tmux/colors.conf 2>/dev/null || true'

      [templates.nvim]
      input_path = '${templates}/nvim-palette.lua'
      output_path = '${cacheHome}/matugen/nvim-palette.lua'
    '';
  };
}
