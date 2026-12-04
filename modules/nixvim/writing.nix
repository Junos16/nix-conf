# Writing: LaTeX, Typst and Markdown notes. Unlike programming languages,
# these tools ship with the editor. PDFs open in zathura.
{ pkgs, ... }:

{
  extraPackages = with pkgs; [
    texlab # LaTeX language server
    tinymist # Typst language server + PDF export (used by typst.lua)
    typstyle # Typst formatter
    zk # notes
    pandoc # Markdown -> PDF (knap)
    tectonic # LaTeX engine for pandoc
    imagemagick # img-clip image processing
  ];

  # LaTeX: compile with latexmk from the system TeX Live, view in zathura.
  plugins.vimtex = {
    enable = true;
    texlivePackage = null;
    settings = {
      view_method = "zathura";
      compiler_method = "latexmk";
      syntax_enabled = 0; # treesitter highlights instead
    };
  };

  # Typst: live preview through a second tinymist client, viewed in zathura.
  # <leader>mp toggles it in Typst buffers.
  extraFiles."lua/user/typst.lua".source = ./lua/typst.lua;

  # Markdown: zk notes, live PDF preview (knap), image pasting.
  plugins.zk = {
    enable = true;
    settings.picker = "fzf_lua";
  };

  extraPlugins = [ pkgs.vimPlugins.knap ];
  globals.knap_settings = {
    mdoutputext = "pdf";
    mdtopdf = "pandoc %docroot% --pdf-engine=tectonic -o %outputfile%";
    mdtopdfviewerlaunch = "zathura %outputfile%";
    mdtopdfviewerrefresh = "none"; # zathura reloads on its own
    delay = 300;
  };

  plugins.img-clip = {
    enable = true;
    settings = {
      default = {
        dir_path = "assets";
        extension = "png";
        file_name = "%Y-%m-%d-%H-%M-%S";
        use_absolute_path = false;
        relative_to_current_file = true;
        process_cmd = "magick - -quality 85 png:-";
      };
      filetypes = {
        markdown = {
          url_encode_path = true;
          template = "![$CURSOR]($FILE_PATH)";
          insert_mode_after_paste = true;
        };
        tex.template = ''
          \begin{figure}[ht]
            \centering
            \includegraphics[width=0.8\textwidth]{$FILE_PATH}
            \caption{$CURSOR}
            \label{fig:$FILE_NAME}
          \end{figure}
        '';
      };
    };
  };

  extraConfigLua = ''
    require("user.typst")

    -- LaTeX snippets inside Markdown
    require("luasnip").filetype_extend("markdown", { "latex", "tex" })
  '';

  keymaps = [
    {
      mode = "n";
      key = "<leader>mp";
      action.__raw = ''function() require("knap").toggle_autopreviewing() end'';
      options.desc = "Markdown live preview";
    }
    {
      mode = "n";
      key = "<leader>mi";
      action = "<cmd>PasteImage<CR>";
      options.desc = "Paste image from clipboard";
    }
    {
      mode = "n";
      key = "<leader>zn";
      action = "<cmd>ZkNew { title = vim.fn.input('Title: ') }<CR>";
      options.desc = "New note";
    }
    {
      mode = "v";
      key = "<leader>zn";
      action = ":'<,'>ZkNewFromTitleSelection<CR>";
      options.desc = "New note from selection";
    }
    {
      mode = "n";
      key = "<leader>zf";
      action = "<cmd>ZkNotes { sort = { 'modified' } }<CR>";
      options.desc = "Find notes";
    }
    {
      mode = "n";
      key = "<leader>zt";
      action = "<cmd>ZkTags<CR>";
      options.desc = "Search tags";
    }
    {
      mode = "n";
      key = "<leader>zi";
      action = "<cmd>ZkInsertLink<CR>";
      options.desc = "Insert link";
    }
    {
      mode = "n";
      key = "<leader>zb";
      action = "<cmd>ZkBacklinks<CR>";
      options.desc = "Backlinks";
    }
  ];
}
