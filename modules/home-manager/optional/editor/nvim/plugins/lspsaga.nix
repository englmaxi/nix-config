_: {
  programs.nixvim = {
    plugins.lspsaga = {
      enable = true;
      settings = {
        ui.code_action = " 󰌵";
        lightbulb.sign = false;
      };
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>ca";
        action = "<cmd>Lspsaga code_action<cr>";
        options.desc = "Show code actions";
      }
      {
        mode = "n";
        key = "K";
        action = "<cmd>Lspsaga hover_doc<cr>";
        options.desc = "Show hover documentation";
      }
      {
        mode = "n";
        key = "<leader>to";
        action = "<cmd>Lspsaga outline<cr>";
        options.desc = "Toggle outline";
      }
      {
        mode = "n";
        key = "<leader>cf";
        action = "<cmd>Lspsaga finder<cr>";
        options.desc = "Find definitions and references";
      }
      {
        mode = "n";
        key = "<leader>cd";
        action = "<cmd>Lspsaga peek_definition<cr>";
        options.desc = "Peek definition";
      }
      {
        mode = "n";
        key = "<leader>cr";
        action = "<cmd>Lspsaga rename<cr>";
        options.desc = "Rename symbol";
      }
      {
        mode = "n";
        key = "<leader>ci";
        action = "<cmd>Lspsaga incoming_calls<cr>";
        options.desc = "Show incoming calls";
      }
      {
        mode = "n";
        key = "<leader>co";
        action = "<cmd>Lspsaga outgoing_calls<cr>";
        options.desc = "Show outgoing calls";
      }
    ];
  };
}
