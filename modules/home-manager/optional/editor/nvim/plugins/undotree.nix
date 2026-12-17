_: {
  programs.nixvim = {
    plugins.undotree = {
      enable = true;
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>tu";
        action = "<cmd>UndotreeToggle<cr>";
        options.desc = "Toggle undo tree";
      }
    ];
  };
}
