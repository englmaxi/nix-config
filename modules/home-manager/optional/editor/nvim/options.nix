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

      winborder = "rounded";

      mouse = "a";
      smoothscroll = true;
      mousescroll = "ver:1,hor:1";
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

      foldlevel = 99;
      foldlevelstart = 4;
      foldnestmax = 99;
      foldcolumn = "0";
      foldtext = "v:lua.require('helpers.folds').custom_foldtext()";
      statuscolumn = "%s%C %l ";
      fillchars = {
        eob = " ";
        fold = " ";
        foldopen = "";
        foldsep = " ";
        foldinner = " ";
        foldclose = "";
      };
    };
    highlightOverride = {
      Folded = {
        bg = "NONE";
      };
    };
    extraConfigLuaPost = ''
      vim.opt.messagesopt:append("pager:<CR>,timeout:4000")
      require("vim._core.ui2").enable({
        enable = true,
        msg = {
          targets = {
            progress = "msg",
          },
        },
      });
    '';
    extraFiles."lua/helpers/folds.lua".text = ''
      local M = {}

      local function append_highlighted_line(result, raw_line, lnum, start_col, end_col)
        local tab_spaces = string.rep(" ", vim.bo.tabstop)
        local buf = ""
        local cur_hl = nil

        for col = start_col, end_col do
          local byte = raw_line:sub(col + 1, col + 1)
          local display_char = (byte == "\t") and tab_spaces or byte

          -- Find the highest-priority syntax capture (ignoring @spell / @nospell)
          local new_hl = nil
          local captures = vim.treesitter.get_captures_at_pos(0, lnum, col)
          for i = #captures, 1, -1 do
            local cap = captures[i].capture
            if cap ~= "spell" and cap ~= "nospell" then
              new_hl = "@" .. cap
              break
            end
          end

          if new_hl ~= cur_hl then
            if buf ~= "" then
              table.insert(result, { buf, cur_hl })
            end
            buf = display_char
            cur_hl = new_hl
          else
            buf = buf .. display_char
          end
        end

        if buf ~= "" then
          table.insert(result, { buf, cur_hl })
        end
      end

      function M.custom_foldtext()
        local start_lnum = vim.v.foldstart
        local end_lnum = vim.v.foldend
        local start_line = vim.fn.getline(start_lnum)
        local end_line = vim.fn.getline(end_lnum)

        -- Trim leading/trailing whitespace on the closing line while tracking exact byte offsets
        local leading_ws = end_line:match("^(%s*)") or ""
        local trailing_ws = end_line:match("(%s*)$") or ""
        local end_start_col = #leading_ws
        local end_end_col = #end_line - #trailing_ws - 1

        local result = {}
        append_highlighted_line(result, start_line, start_lnum - 1, 0, #start_line - 1)
        table.insert(result, { " ... ", "Delimiter" })

        if end_end_col >= end_start_col then
          append_highlighted_line(result, end_line, end_lnum - 1, end_start_col, end_end_col)
        end

        local line_count = end_lnum - start_lnum - 1
        table.insert(result, { string.format("  (+%d lines)", line_count), "Comment" })

        return result
      end

      return M
    '';
  };
}
