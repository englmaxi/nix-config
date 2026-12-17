_: {
  programs.nixvim = {
    plugins.neogen = {
      enable = true;
      settings = {
        snippet_engine = "luasnip";
      };
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>cg";
        action = "<cmd>Neogen<cr>";
        options.desc = "Generate documentation";
      }
    ];
  };
}
