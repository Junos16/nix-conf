# Look, navigation and git.
{ ... }:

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
