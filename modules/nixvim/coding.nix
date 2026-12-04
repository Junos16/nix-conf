# Language support. Nothing language-specific is installed here: language
# servers and formatters come from each project's dev shell. Neovim starts
# any server below whose command is on PATH, and conform skips formatters
# that are missing.
{ pkgs, ... }:

{
  # Provides the server definitions (lsp/<name>.lua) for vim.lsp.config.
  plugins.lspconfig.enable = true;

  extraConfigLua = ''
    vim.lsp.config("*", {
      capabilities = require("blink.cmp").get_lsp_capabilities(),
    })

    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          runtime = { version = "LuaJIT" },
          diagnostics = { globals = { "vim" } },
          telemetry = { enable = false },
        },
      },
    })
    vim.lsp.config("gopls", {
      settings = { gopls = { analyses = { unusedparams = true }, staticcheck = true } },
    })
    vim.lsp.config("pyright", {
      settings = { python = { analysis = { typeCheckingMode = "basic" } } },
    })
    vim.lsp.config("rust_analyzer", {
      settings = { ["rust-analyzer"] = { check = { command = "clippy" } } },
    })
    vim.lsp.config("clangd", {
      cmd = { "clangd", "--background-index", "--clang-tidy" },
    })
    vim.lsp.config("ts_ls", {
      single_file_support = false,
      root_markers = { "package.json" },
    })
    vim.lsp.config("denols", {
      root_markers = { "deno.json", "deno.jsonc" },
    })

    -- Start only the servers whose binary is available (dev shell, direnv).
    local servers = {
      "asm_lsp", "bashls", "clangd", "cmake", "cssls", "csharp_ls", "dartls",
      "denols", "dockerls", "eslint", "gopls", "hls", "html", "jdtls",
      "jsonls", "lua_ls", "marksman", "nixd", "ocamllsp", "pyright", "ruff",
      "rust_analyzer", "taplo", "texlab", "tinymist", "ts_ls", "yamlls", "zls",
    }
    for _, name in ipairs(servers) do
      local config = vim.lsp.config[name]
      local cmd = config and config.cmd
      if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(name)
      end
    end

    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("UserLspConfig", {}),
      callback = function(ev)
        local opts = { buffer = ev.buf }
        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
        vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
        vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)
        vim.keymap.set("n", "<leader>cl", vim.lsp.codelens.run, opts)

        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method("textDocument/codeLens") then
          if vim.lsp.codelens.enable then
            vim.lsp.codelens.enable(true, { bufnr = ev.buf })
          else
            vim.lsp.codelens.refresh({ bufnr = ev.buf })
            vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave" }, {
              buffer = ev.buf,
              callback = function()
                vim.lsp.codelens.refresh({ bufnr = ev.buf })
              end,
            })
          end
        end
      end,
    })
  '';

  plugins = {
    blink-cmp = {
      enable = true;
      settings = {
        keymap = {
          preset = "none";
          "<C-k>" = [
            "select_prev"
            "fallback"
          ];
          "<C-j>" = [
            "select_next"
            "fallback"
          ];
          "<C-b>" = [
            "scroll_documentation_up"
            "fallback"
          ];
          "<C-f>" = [
            "scroll_documentation_down"
            "fallback"
          ];
          "<C-Space>" = [
            "show"
            "show_documentation"
            "hide_documentation"
          ];
          "<C-e>" = [
            "hide"
            "fallback"
          ];
          "<CR>" = [
            "accept"
            "fallback"
          ];
          "<Tab>" = [
            "select_next"
            "snippet_forward"
            "fallback"
          ];
          "<S-Tab>" = [
            "select_prev"
            "snippet_backward"
            "fallback"
          ];
        };
        snippets.preset = "luasnip";
        sources.default = [
          "lsp"
          "snippets"
          "buffer"
          "path"
        ];
        completion = {
          documentation.auto_show = true;
          list.selection = {
            preselect = true;
            auto_insert = false;
          };
        };
      };
    };

    luasnip = {
      enable = true;
      fromVscode = [ { } ];
      settings.delete_check_events = "InsertLeave";
    };
    friendly-snippets.enable = true;

    conform-nvim = {
      enable = true;
      settings = {
        format_on_save = {
          timeout_ms = 500;
          lsp_format = "fallback";
        };
        formatters_by_ft = {
          c = [ "clang_format" ];
          cpp = [ "clang_format" ];
          cmake = [ "cmake_format" ];
          zig = [ "zigfmt" ];
          rust = [ "rustfmt" ];
          go = [
            "goimports"
            "gofumpt"
          ];
          python = [ "black" ];
          java = [ "google-java-format" ];
          cs = [ "csharpier" ];
          dart = [ "dart_format" ];
          haskell = [ "fourmolu" ];
          ocaml = [ "ocamlformat" ];
          nix = [ "nixfmt" ];
          lua = [ "stylua" ];
          sh = [ "beautysh" ];
          bash = [ "beautysh" ];
          zsh = [ "beautysh" ];
          javascript = [ "prettier" ];
          javascriptreact = [ "prettier" ];
          typescript = [ "prettier" ];
          typescriptreact = [ "prettier" ];
          html = [ "prettier" ];
          css = [ "prettier" ];
          scss = [ "prettier" ];
          json = [ "prettier" ];
          jsonc = [ "prettier" ];
          yaml = [ "prettier" ];
          toml = [ "taplo" ];
          tex = [ "latexindent" ];
          typst = [ "typstyle" ];
        };
      };
    };

    treesitter = {
      enable = true;
      settings.highlight.enable = true;
      grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
        asm
        bash
        c
        cmake
        cpp
        css
        dart
        go
        haskell
        html
        http
        java
        javascript
        json
        latex
        lua
        make
        markdown
        markdown_inline
        meson
        ninja
        nix
        ocaml
        python
        query
        regex
        rust
        toml
        tsx
        typescript
        typst
        vim
        vimdoc
        yaml
        zig
      ];
    };
  };
}
