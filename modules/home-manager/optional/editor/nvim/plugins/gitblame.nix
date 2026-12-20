_: {
  programs.nixvim.plugins.gitblame = {
    enable = true;
    settings = {
      set_extmark_options = {
        virt_text_pos = "eol_right_align";
        hl_mode = "combine";
      };
      date_format = "%r • %d %b %Y • %H:%M";
    };
  };
  programs.nixvim.keymaps = let
    blame = key: cmd: desc: {
      inherit key;
      mode = "n";
      action = "<cmd>GitBlame${cmd}<cr>";
      options.desc = desc;
    };
  in [
    (blame "<leader>tb" "Toggle" "Toggle inline Git blame")
    (blame "<leader>gy" "CopyFileURL" "Copy remote URL for current line")
    (blame "<leader>gY" "CopySHA" "Copy commit hash for current line")
    (blame "<leader>go" "OpenFileURL" "Open file in remote repository")
  ];
}
