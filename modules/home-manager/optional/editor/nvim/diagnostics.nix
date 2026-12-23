_: {
  programs.nixvim = {
    diagnostic.settings = {
      severity_sort = true;
      float.source = true;
      virtual_text = {
        current_line = false;
        prefix = "󱓻 ";
        source = "if_many";
      };
      virtual_lines = {
        current_line = true;
        overflow = "wrap";
        format.__raw = ''
          function(diagnostic)
            local win = vim.api.nvim_get_current_win()
            local wininfo = vim.fn.getwininfo(win)[1]
            local text_width = vim.api.nvim_win_get_width(win) - (wininfo and wininfo.textoff or 0)
            local max_width = math.max(20, text_width - diagnostic.col - 8)

            local msg = diagnostic.code
                and string.format("%s: %s", diagnostic.code, diagnostic.message)
              or diagnostic.message

            local lines = {}
            for paragraph in msg:gmatch("([^\n]+)") do
              local current = ""
              for word in paragraph:gmatch("%S+") do
                if current == "" then
                  current = word
                elseif vim.fn.strdisplaywidth(current .. " " .. word) <= max_width then
                  current = current .. " " .. word
                else
                  table.insert(lines, current)
                  current = word
                end
              end
              if current ~= "" then
                table.insert(lines, current)
              end
            end

            return table.concat(lines, "\n")
          end
        '';
      };
      signs = false;
      # signs.text = ["" "" "󰋼" "󰌵"];
    };

    keymaps = let
      jump = key: count: severity: desc: {
        inherit key;
        mode = "n";
        action.__raw = ''
          function()
            vim.diagnostic.jump({ count = ${count}, severity = vim.diagnostic.severity.${severity} })
          end
        '';
        options.desc = desc;
      };
    in [
      (jump "[e" "-vim.v.count1" "ERROR" "Previous error")
      (jump "]e" "vim.v.count1" "ERROR" "Next error")
      (jump "[w" "-vim.v.count1" "WARN" "Previous warning")
      (jump "]w" "vim.v.count1" "WARN" "Next warning")
      {
        mode = "n";
        key = "<leader>ce";
        action = "<cmd>lua vim.diagnostic.open_float({ scope = 'line' })<cr>";
        options.desc = "Show diagnostics for line";
      }
      {
        mode = "n";
        key = "<leader>tE";
        action.__raw = ''
          function()
            local filter = { bufnr = 0 }
            vim.diagnostic.enable(not vim.diagnostic.is_enabled(filter), filter)
          end
        '';
        options.desc = "Toggle diagnostics for buffer";
      }
    ];
  };
}
