_: {
  programs.nixvim.plugins.codediff = {
    enable = true;
    settings.keymaps = {
      view = {
        toggle_explorer = "<leader>gE";
        focus_explorer = "<leader>ge";
        toggle_staged_view = "<leader>gv";
        toggle_compact = "<leader>gC";
      };
      conflict = {
        accept_current = "<leader>gxo";
        accept_incoming = "<leader>gxt";
        accept_both = "<leader>gxb";
        discard = "<leader>gxn";
        accept_all_current = "<leader>gxO";
        accept_all_incoming = "<leader>gxT";
        accept_all_both = "<leader>gxB";
        discard_all = "<leader>gxN";
      };
    };
  };
  programs.nixvim.keymaps = let
    git = key: cmd: desc: {
      mode = "n";
      key = "<leader>g${key}";
      action = "<cmd>${cmd}<cr>";
      options.desc = desc;
    };
  in [
    (git "D" "CodeDiff" "Open CodeDiff")
    (git "l" "CodeDiff history %" "Show file history")
    (git "L" "CodeDiff history" "Show repository history")
    {
      mode = "n";
      key = "<leader>gf";
      action = ":CodeDiff ";
      options.desc = "Diff against branch or revision";
    }
  ];
}
