{pkgs, ...}: {
  programs.nixvim = {
    extraPackages = with pkgs; [
      clang
      zig
    ];

    plugins = {
      treesitter = {
        enable = true;

        highlight.enable = true;
        indent.enable = true;
        folding = {
          enable = true;
          disable = ["nix" "markdown"];
        };
      };
      treesitter-context.enable = true;
      treesitter-textobjects.enable = true;
    };

    keymaps = let
      textobject = mode: key: module: method: capture: desc: {
        inherit mode key;
        action = "<cmd>lua require('nvim-treesitter-textobjects.${module}').${method}('@${capture}')<cr>";
        options.desc = desc;
      };
      move = key: textobject ["n" "x" "o"] key "move";
      swap = key: method: textobject "n" key "swap" method "parameter.inner";
    in [
      (move "[g" "goto_previous_start" "function.outer" "Previous function")
      (move "]g" "goto_next_start" "function.outer" "Next function")
      (move "[G" "goto_previous_end" "function.outer" "Previous function end")
      (move "]G" "goto_next_end" "function.outer" "Next function end")
      (move "[v" "goto_previous_start" "parameter.inner" "Previous argument")
      (move "]v" "goto_next_start" "parameter.inner" "Next argument")
      (swap "<leader>c<" "swap_previous" "Swap with previous argument")
      (swap "<leader>c>" "swap_next" "Swap with next argument")
    ];
  };
}
