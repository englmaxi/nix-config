_: {
  programs.nixvim = {
    autoGroups.EditorDefaults.clear = true;
    autoCmd = map (cmd: cmd // {group = "EditorDefaults";}) [
      {
        event = ["TextYankPost" "TextPutPost"];
        command = "lua vim.hl.hl_op()";
      }
      {
        event = "BufReadPost";
        desc = "Restore last cursor position";
        callback.__raw = ''
          function(ev)
            if vim.bo[ev.buf].buftype ~= "" or vim.bo[ev.buf].filetype:match('^git') then return end
            local pos = vim.api.nvim_buf_get_mark(ev.buf, '"')
            if pos[1] > 1 and pos[1] <= vim.api.nvim_buf_line_count(ev.buf) then
              vim.api.nvim_win_set_cursor(0, pos)
            end
          end
        '';
      }
      {
        event = "FileType";
        pattern = ["help" "man" "qf" "checkhealth" "lspinfo" "notify"];
        command = "if empty(maparg('q', 'n')) | nnoremap <buffer> <silent> q <cmd>close<cr>| endif";
      }
      {
        event = ["FileType"];
        pattern = ["nix"];
        callback.__raw = ''
          function()
            vim.opt_local.foldenable = false
            vim.opt_local.foldcolumn = "0"
          end
        '';
      }
      {
        event = ["VimEnter" "BufAdd" "BufDelete" "BufWipeout"];
        callback = {
          __raw = ''
            function()
              vim.schedule(function()
                local listed_bufs = vim.fn.getbufinfo({ buflisted = 1 })
                vim.opt.showtabline = (#listed_bufs > 1) and 2 or 1
              end)
            end
          '';
        };
      }
      {
        # workaround for invisible lualine during mini.pick
        event = "User";
        pattern = "MiniPickStart";
        callback.__raw = ''
          function()
            require('lualine').refresh({
              force = true,
              place = { 'statusline' },
              trigger = 'autocmd',
            })
            vim.cmd('redraw')
          end
        '';
      }
    ];
  };
}
