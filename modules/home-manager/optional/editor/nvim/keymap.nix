_: {
  programs.nixvim = {
    globals.mapleader = " ";
    globals.maplocalleader = ",";

    extraConfigVim = ''
      cabbrev W w
    '';

    keymaps = let
      toList = x:
        if builtins.isList x
        then x
        else [x];

      kmOpts = mode: keys: action: desc: opts:
        builtins.concatMap
        (
          m:
            map (k: {
              mode = m;
              key = k;
              inherit action;
              options =
                {
                  inherit desc;
                  silent = true;
                }
                // opts;
            }) (toList keys)
        )
        (toList mode);

      km = mode: keys: action: desc:
        kmOpts mode keys action desc {};
      copy = key: expr: desc:
        km "n" "<leader>y${key}" "<cmd>let @+ = ${expr}<CR>" desc;
    in
      # Mode switching
      km "i" "jj" "<Esc>" "Enter Normal mode"
      ++ km "n" "<Esc>" ''<cmd>nohlsearch | call nvim_buf_clear_namespace(0, nvim_create_namespace("nvim.multicursor"), 0, -1)<CR>'' "Clear search highlights and extra cursors"
      ++ km "t" "<Esc><Esc>" "<C-\\><C-n>" "Enter Normal mode"
      # Navigation and editing
      ++ km "n" "<C-d>" "<C-d>zz" "Scroll down and center"
      ++ km "n" "<C-u>" "<C-u>zz" "Scroll up and center"
      # Clipboard
      ++ km ["n" "x"] "<leader>x" "\"_d" "Delete without yanking"
      ++ copy "a" "expand('%:p')" "Copy absolute path"
      ++ copy "r" "expand('%:p:.')" "Copy path relative to working directory"
      ++ copy "f" "expand('%:t')" "Copy file name"
      ++ copy "d" "expand('%:p:h')" "Copy directory"
      ++ copy "l" "expand('%:p') .. ':' .. line('.')" "Copy path and line number"
      ++ km "n" "<leader>pd" "<cmd>cd %:p:h<CR>" "Change directory to current file's folder"
      ++ km "n" "<leader>oe" "<cmd>lua vim.ui.open(vim.fn.expand('%:p:h'))<CR>" "Open directory externally"
      # Window navigation
      ++ km "n" ["<C-h>" "<C-Left>"] "<C-w>h" "Move focus left"
      ++ km "n" ["<C-j>" "<C-Down>"] "<C-w>j" "Move focus down"
      ++ km "n" ["<C-k>" "<C-Up>"] "<C-w>k" "Move focus up"
      ++ km "n" ["<C-l>" "<C-Right>"] "<C-w>l" "Move focus right"
      ++ km "n" "<C-w><S-Left>" "<C-w>H" "Move window to left edge"
      ++ km "n" "<C-w><S-Down>" "<C-w>J" "Move window to bottom edge"
      ++ km "n" "<C-w><S-Up>" "<C-w>K" "Move window to top edge"
      ++ km "n" "<C-w><S-Right>" "<C-w>L" "Move window to right edge"
      # Window management
      ++ km "n" "<leader>ww" "<cmd>write ++p<CR>" "Save file and create missing directories"
      ++ km "n" "<leader>ws" "<cmd>split<CR>" "Horizontal split"
      ++ km "n" "<leader>wv" "<cmd>vsplit<CR>" "Vertical split"
      ++ km "n" "<leader>wd" "<cmd>close<CR>" "Close window"
      ++ km "n" "<leader>wo" "<cmd>only<CR>" "Close other windows"
      ++ km "n" "<leader>w=" "<C-w>=" "Equalize window sizes"
      # Buffer navigation
      ++ km "n" ["<S-h>" "<S-Left>"] "<cmd>bprevious<CR>" "Previous buffer"
      ++ km "n" ["<S-l>" "<S-Right>"] "<cmd>bnext<CR>" "Next buffer"
      # Buffer management
      ++ km "n" "<leader>bd" "<cmd>lua MiniBufremove.delete()<CR>" "Delete buffer"
      ++ km "n" "<leader>bD" "<cmd>lua MiniBufremove.delete(0, true)<CR>" "Force delete buffer"
      ++ km "n" "<leader>bn" "<cmd>enew<CR>" "New buffer"
      # Build, quickfix and location lists
      ++ km "n" "<leader>lb" "<cmd>wall<CR><cmd>make<CR><cmd>cwindow<CR>" "Build project"
      ++ km "n" "<leader>lc" "<cmd>cc<CR>" "Jump to current quickfix entry"
      ++ km "n" "<leader>lq" "<cmd>copen<CR>" "Open quickfix list"
      ++ km "n" "<leader>lQ" "<cmd>cclose<CR>" "Close quickfix list"
      ++ km "n" "<leader>ll" "<cmd>lopen<CR>" "Open location list"
      ++ km "n" "<leader>lL" "<cmd>lclose<CR>" "Close location list"
      # Arrow aliases for folds and horizontal scrolling
      ++ km ["n" "x" "o"] "z<Down>" "zj" "Go to next fold start"
      ++ km ["n" "x" "o"] "z<Up>" "zk" "Go to previous fold end"
      ++ km "n" "z<S-Left>" "zH" "Scroll half a screen left"
      ++ km "n" "z<S-Right>" "zL" "Scroll half a screen right"
      # Use mini.move with arrow keys
      ++ kmOpts ["n" "x"] "<A-Left>" "<A-h>" "Move left" {remap = true;}
      ++ kmOpts ["n" "x"] "<A-Down>" "<A-j>" "Move down" {remap = true;}
      ++ kmOpts ["n" "x"] "<A-Up>" "<A-k>" "Move up" {remap = true;}
      ++ kmOpts ["n" "x"] "<A-Right>" "<A-l>" "Move right" {remap = true;}
      # Window options
      ++ km "n" "<leader>tw" "<cmd>setlocal wrap!<CR>" "Toggle line wrapping"
      ++ km "n" "<leader>tn" "<cmd>setlocal relativenumber!<CR>" "Toggle relative numbers"
      ++ km "n" "<leader>tl" "<cmd>setlocal list!<CR>" "Toggle whitespace characters"
      ++ km "n" "<leader>tf" {
        __raw = ''
          function()
            if vim.wo.foldcolumn == "0" then
              vim.wo.foldcolumn = "1"
            else
              vim.wo.foldcolumn = "0"
            end
          end
        '';
      } "Toggle fold column";
  };
}
