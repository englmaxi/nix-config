_: {
  programs.nixvim.plugins.telescope = {
    enable = true;
    settings = {
      defaults.mappings = let
        scroll = {
          "<C-Left>" = "preview_scrolling_left";
          "<C-Right>" = "preview_scrolling_right";
          "<M-Left>" = "results_scrolling_left";
          "<M-Right>" = "results_scrolling_right";
        };
      in {
        i = scroll;
        n =
          scroll
          // {
            "<S-Left>" = "move_to_top";
            "<S-Right>" = "move_to_bottom";
          };
      };
    };
    extensions.advanced-git-search = {
      enable = true;
      settings = {
        entry_default_author_or_date = "both";
      };
    };
    keymaps = let
      picker = action: desc: {
        inherit action;
        options.desc = desc;
      };
    in {
      "<leader><leader>" = picker "buffers" "Find buffers";
      "<leader>sa" = picker "find_files hidden=true no_ignore=true" "Find files";
      "<leader>sc" = picker "commands" "Search commands";
      "<leader>sd" = picker "diagnostics" "Search diagnostics";
      "<leader>sg" = picker "live_grep" "Grep project";
      "<leader>sh" = picker "help_tags" "Search help";
      "<leader>sk" = picker "keymaps" "Search keymaps";
      "<leader>sl" = picker "advanced_git_search search_log_content_file" "Search Git history for current file";
      "<leader>sm" = picker "man_pages" "Search man pages";
      "<leader>s\"" = picker "registers" "Search registers";
      "<leader>sr" = picker "resume" "Resume last search";
      "<leader>sR" = picker "oldfiles" "Find recent files";
      "<leader>ss" = picker "lsp_document_symbols" "Search document symbols";
      "<leader>sS" = picker "lsp_dynamic_workspace_symbols" "Search workspace symbols";
      "<leader>sw" = picker "grep_string" "Search for word under cursor";
    };
  };
  programs.nixvim.keymaps = [
    {
      mode = "n";
      key = "<leader>st";
      action = "<cmd>TodoTelescope<cr>";
      options.desc = "Search TODO comments";
    }
    {
      mode = "n";
      key = "<leader>sf";
      action.__raw = ''
        function()
          if not pcall(require("telescope.builtin").git_files, {recursive_submodules = true}) then
            require("telescope.builtin").find_files()
          end
        end
      '';
      options.desc = "Search project files";
    }
    {
      mode = "n";
      key = "<leader>/";
      action.__raw = ''
        function()
          require('telescope.builtin').current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
            winblend = 10,
            previewer = false,
          }))
        end
      '';
      options.desc = "Fuzzily search in current buffer";
    }
    {
      mode = "n";
      key = "<leader>s/";
      action.__raw = ''
        function()
          require('telescope.builtin').live_grep({
            grep_open_files = true,
            prompt_title = "Live Grep in Open Files"
          })
        end
      '';
      options.desc = "Grep open files";
    }
    {
      mode = "n";
      key = "<leader>s.";
      action.__raw = ''
        function()
          require('telescope.builtin').find_files({
            cwd = require('telescope.utils').buffer_dir(),
          })
        end
      '';
      options.desc = "Find files in current buffer directory";
    }
  ];
}
