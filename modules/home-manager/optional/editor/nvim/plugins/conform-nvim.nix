{
  lib,
  pkgs,
  ...
}: {
  programs.nixvim.plugins.conform-nvim = {
    enable = true;
    settings = {
      formatters = {
        alejandra = {
          command = lib.getExe pkgs.alejandra;
        };
        squeeze_blanks = {
          command = lib.getExe' pkgs.coreutils "cat";
        };
        shfmt = {
          command = lib.getExe pkgs.shfmt;
          args = ["-i" "2"];
        };
        ruff_format = {
          command = lib.getExe pkgs.ruff;
        };
        stylua = {
          command = lib.getExe pkgs.stylua;
        };
        prettierd = {
          command = lib.getExe pkgs.prettierd;
        };
        rustfmt = {
          command = lib.getExe pkgs.rustfmt;
        };
        clang_format = {
          command = lib.getExe' pkgs.clang-tools "clang-format";
        };
        xml-formatter = {
          command = lib.getExe pkgs.xmlformat;
        };
        qmlformat = {
          command = lib.getExe' pkgs.kdePackages.qtdeclarative "qmlformat";
        };
      };
      formatters_by_ft = {
        nix = ["alejandra"];
        bash = ["shfmt"];
        sh = ["shfmt"];
        python = ["ruff_format"];
        c = ["clang_format"];
        cpp = ["clang_format"];
        lua = ["stylua"];
        javascript = ["prettierd"];
        typescript = ["prettierd"];
        html = ["prettierd"];
        rust = ["rustfmt"];
        xml = ["xml-formatter"];
        qml = ["qmlformat"];
        "_" = [
          "squeeze_blanks"
          "trim_whitespace"
          "trim_newlines"
        ];
      };
    };
  };
  programs.nixvim.keymaps = [
    {
      mode = "n";
      key = "<leader>ff";
      action.__raw = ''
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end
      '';
      options.desc = "Format buffer";
    }
    {
      mode = "n";
      key = "<leader>fc";
      action.__raw = ''
        function()
          -- Start at the bottom so edits do not move the remaining hunks.
          local hunks = require('gitsigns').get_hunks() or {}
          for i = #hunks, 1, -1 do
            local added = hunks[i].added
            if added.count > 0 then
              local last = added.start + added.count - 1
              require('conform').format({ range = {
                start = { added.start, 0 }, ['end'] = { last, #vim.fn.getline(last) },
              } })
            end
          end
        end
      '';
      options.desc = "Format changed lines";
    }
    {
      mode = "x";
      key = "<leader>fs";
      action.__raw = ''
        function()
          local mode = vim.fn.mode()
          if mode == vim.keycode('<C-v>') then
            return vim.notify('Select characters or lines to format', vim.log.levels.WARN)
          end
          -- Use the live selection and include the last byte for range formatters.
          local region = vim.fn.getregionpos(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = mode })
          local first, last = region[1][1], region[#region][2]
          require('conform').format({
            async = true,
            lsp_format = 'fallback',
            range = {
              start = { first[2], math.max(0, first[3] - 1) },
              ['end'] = { last[2], last[3] },
            },
          })
        end
      '';
      options.desc = "Format selection";
    }
  ];
  home.file.".clang-format".text = ''
    BasedOnStyle: LLVM
    AllowShortFunctionsOnASingleLine: Empty
    ColumnLimit: 100
    EnumTrailingComma: Insert
    IndentWidth: 4
    InsertBraces: true
    InsertNewlineAtEOF: true
  '';
}
