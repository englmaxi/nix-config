_: {
  programs.nixvim = {
    plugins.gitsigns = {
      enable = true;
    };
    keymaps = let
      signs = key: action: desc: {
        inherit key;
        mode = "n";
        action = "<cmd>Gitsigns ${action}<cr>";
        options.desc = desc;
      };
    in [
      (signs "<leader>tg" "toggle_signs" "Toggle Git signs")
      (signs "[h" "nav_hunk prev" "Previous Git hunk")
      (signs "]h" "nav_hunk next" "Next Git hunk")
      (signs "<leader>gc" "preview_hunk_inline" "Preview hunk inline")
      (signs "<leader>gp" "preview_hunk" "Preview hunk")
      (signs "<leader>gb" "blame" "Blame file")
      (signs "<leader>gd" "diffthis" "Diff current file")
      (signs "<leader>gr" "reset_hunk" "Reset hunk")
      (signs "<leader>gs" "stage_hunk" "Stage or unstage hunk")
      (signs "<leader>gS" "stage_buffer" "Stage buffer")
      {
        mode = "x";
        key = "<leader>gs";
        action = ":Gitsigns stage_hunk<cr>";
        options.desc = "Stage or unstage selected lines";
      }
      {
        mode = "x";
        key = "<leader>gr";
        action = ":Gitsigns reset_hunk<cr>";
        options.desc = "Reset selected lines";
      }
      {
        mode = ["o" "x"];
        key = "ih";
        action = "<cmd>Gitsigns select_hunk<cr>";
        options.desc = "Select Git hunk";
      }
    ];
  };
}
