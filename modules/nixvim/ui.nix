# Look, navigation and git.
{ pkgs, ... }:

{
  colorschemes.tokyonight = {
    enable = true;
    settings = {
      style = "night";
      transparent = true;
      styles = {
        sidebars = "transparent";
        floats = "transparent";
      };
    };
  };

  plugins = {
    web-devicons.enable = true;
    which-key.enable = true;

    lualine = {
      enable = true;
      settings = {
        options = {
          theme = "auto";
          globalstatus = true;
          component_separators = {
            left = "│";
            right = "│";
          };
          section_separators = {
            left = "";
            right = "";
          };
        };
        sections = {
          lualine_a = [ "mode" ];
          lualine_b = [
            "branch"
            "diff"
            "diagnostics"
          ];
          lualine_c = [
            {
              __unkeyed-1 = "filename";
              file_status = true;
              path = 1;
            }
          ];
          lualine_x = [
            "lsp_status"
            "encoding"
            "fileformat"
            "filetype"
          ];
          lualine_y = [ "progress" ];
          lualine_z = [ "location" ];
        };
      };
    };

    bufferline = {
      enable = true;
      settings.options.always_show_bufferline = true;
    };

    indent-blankline = {
      enable = true;
      settings = {
        indent = {
          char = "│";
          tab_char = "│";
        };
        scope.enabled = true;
        exclude.filetypes = [
          "help"
          "lazygit"
          "which-key"
        ];
      };
    };

    illuminate.enable = true;
    colorizer.enable = true;

    fzf-lua.enable = true;
    nvim-autopairs.enable = true;
    nvim-surround.enable = true;

    gitsigns = {
      enable = true;
      settings.on_attach.__raw = ''
        function(bufnr)
          local gs = require("gitsigns")
          local function map(mode, l, r, desc)
            vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
          end

          map("n", "]c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "]c", bang = true })
            else
              gs.nav_hunk("next")
            end
          end, "Next hunk")
          map("n", "[c", function()
            if vim.wo.diff then
              vim.cmd.normal({ "[c", bang = true })
            else
              gs.nav_hunk("prev")
            end
          end, "Prev hunk")

          map("n", "<leader>hs", gs.stage_hunk, "Stage/unstage hunk")
          map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
          map("n", "<leader>hS", gs.stage_buffer, "Stage buffer")
          map("n", "<leader>hR", gs.reset_buffer, "Reset buffer")
          map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
          map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line")
          map("n", "<leader>tb", gs.toggle_current_line_blame, "Toggle line blame")
          map("n", "<leader>hd", gs.diffthis, "Diff this")
          map("n", "<leader>hD", function() gs.diffthis("~") end, "Diff this ~")
          map("n", "<leader>td", gs.preview_hunk_inline, "Show deleted lines")
        end
      '';
    };

    lazygit.enable = true;
  };

  keymaps =
    let
      cmd = key: command: desc: {
        mode = "n";
        inherit key;
        action = "<cmd>${command}<CR>";
        options = {
          inherit desc;
          silent = true;
        };
      };
    in
    [
      # fzf-lua
      (cmd "<leader>ff" "FzfLua files" "Find files")
      (cmd "<leader>fg" "FzfLua live_grep" "Live grep")
      (cmd "<leader>fb" "FzfLua buffers" "Find buffers")
      (cmd "<leader>fh" "FzfLua help_tags" "Find help")
      (cmd "<leader>fs" "FzfLua git_status" "Git status")
      (cmd "<leader>fc" "FzfLua git_commits" "Git commits")

      # git
      (cmd "<leader>gg" "LazyGit" "LazyGit")

      # buffers
      (cmd "<C-Tab>" "BufferLineCycleNext" "Next buffer")
      (cmd "<C-S-Tab>" "BufferLineCyclePrev" "Previous buffer")
      (cmd "<leader>c" "bdelete" "Close buffer")
      (cmd "<leader>C" "%bdelete|edit#|bdelete#" "Close other buffers")

      # comments: Neovim's built-in gc / gcc
      {
        mode = "n";
        key = "<leader>/";
        action = "gcc";
        options = {
          remap = true;
          desc = "Toggle comment";
        };
      }
      {
        mode = "v";
        key = "<leader>/";
        action = "gc";
        options = {
          remap = true;
          desc = "Toggle comment";
        };
      }
    ]
    ++ map (i: cmd "<leader>${toString i}" "BufferLineGoToBuffer ${toString i}" "Go to buffer ${toString i}") (
      builtins.genList (i: i + 1) 9
    );

  # Follow the desktop's wallpaper colours. DMS runs matugen on every
  # wallpaper change, which writes a base16 palette (desktop/matugen.nix);
  # it is applied on start and live when it changes. Without that file
  # (servers, macOS) tokyonight stays.
  extraPlugins = [ pkgs.vimPlugins.mini-nvim ];
  extraConfigLua = ''
    local palette_dir = (vim.env.XDG_CACHE_HOME or (vim.env.HOME .. "/.cache")) .. "/matugen"
    local palette_file = palette_dir .. "/nvim-palette.lua"

    -- Glass: drop backgrounds so the terminal's translucency shows through.
    local function clear_bg()
      for _, name in ipairs({
        "Normal", "NormalNC", "NormalFloat", "FloatBorder", "SignColumn",
        "LineNr", "CursorLineNr", "FoldColumn", "EndOfBuffer",
        "StatusLine", "StatusLineNC", "TabLineFill", "WinBar", "WinBarNC",
      }) do
        local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
        hl.bg, hl.ctermbg = nil, nil
        vim.api.nvim_set_hl(0, name, hl)
      end
    end

    local function apply_palette()
      local ok, palette = pcall(dofile, palette_file)
      if not ok or type(palette) ~= "table" then
        return
      end
      require("mini.base16").setup({ palette = palette })
      vim.g.colors_name = "matugen"
      clear_bg()
      vim.api.nvim_exec_autocmds("ColorScheme", { modeline = false })
    end

    apply_palette()

    if vim.fn.isdirectory(palette_dir) == 1 then
      local watcher = vim.uv.new_fs_event()
      watcher:start(palette_dir, {}, vim.schedule_wrap(function(_, filename)
        if filename == "nvim-palette.lua" then
          apply_palette()
        end
      end))
    end
  '';

  # Keep the tab line and winbar transparent like the rest of the UI.
  autoCmd = [
    {
      event = [
        "UIEnter"
        "ColorScheme"
      ];
      command = "hi TabLineFill guibg=NONE ctermbg=NONE | hi WinBar guibg=NONE ctermbg=NONE";
    }
  ];
}
