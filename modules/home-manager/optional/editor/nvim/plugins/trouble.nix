_: {
  programs.nixvim = {
    plugins.trouble = {
      enable = true;
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>tD";
        action = "<cmd>Trouble diagnostics toggle focus=false<cr>";
        options.desc = "Toggle diagnostics window for all buffers";
      }
      {
        mode = "n";
        key = "<leader>td";
        action = "<cmd>Trouble diagnostics toggle filter.buf=0 focus=false<cr>";
        options.desc = "Toggle diagnostics window for current buffer";
      }
    ];
  };
}
