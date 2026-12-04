{
  globals = {
    mapleader = " ";
    maplocalleader = " ";
  };

  opts = {
    number = true;
    relativenumber = true;

    clipboard = "unnamedplus";
    scrolloff = 8;

    expandtab = true;
    shiftwidth = 4;
    tabstop = 4;
    softtabstop = 4;
    smarttab = true;
    smartindent = true;
    autoindent = true;
    breakindent = true;

    cursorline = true;
    undofile = true;
    mouse = "a";

    showmode = false;
    signcolumn = "yes";
    splitright = true;
    splitbelow = true;

    ignorecase = true;
    smartcase = true;

    conceallevel = 2;
    wrap = true;
    linebreak = true;
  };

  # Plain-Lua keymaps (insert-mode movement, markdown link pasting),
  # kept as a Lua file because they contain functions.
  extraFiles."lua/user/keymaps.lua".source = ./lua/keymaps.lua;

  extraConfigLua = ''
    require("user.keymaps")
  '';
}
