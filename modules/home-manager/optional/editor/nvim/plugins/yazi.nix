_: {
  programs.nixvim.plugins.yazi = {
    enable = true;
  };
  programs.nixvim.keymaps = [
    {
      mode = "n";
      key = "<leader>--";
      action = "<cmd>Yazi toggle<CR>";
      options.desc = "Resume Yazi";
    }
    {
      mode = "n";
      key = "<leader>-.";
      action = "<cmd>Yazi<CR>";
      options.desc = "Open Yazi at current file";
    }
  ];
}
