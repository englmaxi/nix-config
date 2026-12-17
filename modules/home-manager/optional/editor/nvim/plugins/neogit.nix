_: {
  programs.nixvim = {
    plugins.neogit = {
      enable = true;
      settings.mappings = {
        status = {
          "<down>" = "MoveDown";
          "<up>" = "MoveUp";
          "<c-down>" = "PeekDown";
          "<c-up>" = "PeekUp";
        };
        rebase_editor = {
          "g<down>" = "MoveDown";
          "g<up>" = "MoveUp";
        };
      };
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>gg";
        action = "<cmd>Neogit<cr>";
        options.desc = "Open Neogit";
      }
      {
        mode = "n";
        key = "<leader>gw";
        action = "<cmd>Neogit worktree<cr>";
        options.desc = "Manage Git worktrees";
      }
    ];
  };
}
