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
      };
      signs.text = ["" "" "󰋼" "󰌵"];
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
