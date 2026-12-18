_: {
  programs.nixvim = {
    globals.have_nerd_font = true;
    opts = {
      number = true;
      relativenumber = true;
      cursorline = true;
      wrap = false;
      breakindent = true;
      scrolloff = 3;
      scrolloffpad = 1;
      sidescrolloff = 10;

      tabstop = 4;
      shiftwidth = 4;
      softtabstop = 4;
      expandtab = true;
      smartindent = true;

      ignorecase = true;
      smartcase = true;

      signcolumn = "yes";
      colorcolumn = "80";

      undodir = "~/.undodir";
      undofile = true;
      writebackup = false;

      mouse = "a";
      showmode = false;
      clipboard = "unnamedplus";

      updatetime = 250;
      timeoutlen = 500;
      ttimeoutlen = 0;

      splitright = true;
      splitbelow = true;
      switchbuf = "useopen,uselast";

      list = true;
      listchars = {
        tab = " ";
        trail = "·";
        nbsp = "␣";
      };

      inccommand = "split";

      confirm = true;

      exrc = true;
    };
  };
}
