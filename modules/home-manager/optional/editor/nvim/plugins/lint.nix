{
  inputs,
  pkgs,
  ...
}: {
  programs.nixvim = {
    plugins.lint = {
      enable = true;
      autoCmd.callback.__raw = ''
        function()
          if not vim.b.disable_lint then require('lint').try_lint() end
        end
      '';
      linters = {
        cppcheck = {
          args = let
            misraAddon = pkgs.writeText "misra.json" (builtins.toJSON {
              script = "misra.py";
              args = [
                "--rule-texts=${inputs.misra-rules}/misra_c_2012__headlines_for_cppcheck\\ -\\ AMD1+AMD2.txt"
              ];
            });
            suppressionList = pkgs.writeText "cppcheck-suppression-list" ''
              misra-c2012-2.4  # we do not care for not used tag declarations
              misra-c2012-2.5  # we do not care for not used macro declarations
              misra-c2012-8.7  # checking external linkage can not be done without a database
              misra-c2012-17.3 # implicit declarations are better handled by clangd
              misra-c2012-19.2 # unions are a very useful tool in embedded C
              misra-c2012-21.6 # do not warn about the Standard Library input/output functions
              misra-config     # misra config warnings
              unknownMacro     # handled by clangd
            '';
          in [
            "--enable=warning,style,performance,portability"
            "--inline-suppr"
            "--quiet"
            "--template={file}:{line}:{column}: [{id}] {severity}: {message}"
            "--suppressions-list=${suppressionList}"
            {
              __raw = ''
                function()
                  local root = vim.fs.root(0, '.git') or vim.fn.getcwd()
                  local cache = vim.fs.joinpath(vim.fn.stdpath('cache'), 'cppcheck', vim.fn.sha256(root))
                  if vim.b.disable_misra then cache = vim.fs.joinpath(cache, 'no-misra') end
                  vim.fn.mkdir(cache, 'p')
                  return '--cppcheck-build-dir=' .. cache
                end
              '';
            }
            {
              __raw = ''
                function()
                  if not vim.b.disable_misra then return '--addon=${misraAddon}' end
                end
              '';
            }
          ];
        };
      };
      lintersByFt = {
        c = ["cppcheck"];
        dockerfile = ["hadolint"];
        nix = ["statix"];
        make = ["checkmake"];
        sh = ["shellcheck"];
        bash = ["shellcheck"];
      };
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>cl";
        action = "<cmd>lua require('lint').try_lint()<cr>";
        options.desc = "Run linters for current file";
      }
      {
        mode = "n";
        key = "<leader>tL";
        action.__raw = ''
          function()
            vim.b.disable_lint = not vim.b.disable_lint
            vim.notify('Lint on save: ' .. (vim.b.disable_lint and 'off' or 'on'))
          end
        '';
        options.desc = "Toggle automatic linting for buffer";
      }
      {
        mode = "n";
        key = "<leader>tm";
        action.__raw = ''
          function()
            if vim.bo.filetype ~= 'c' then return vim.notify('MISRA checks require a C buffer') end
            vim.b.disable_misra = not vim.b.disable_misra
            require('lint').try_lint('cppcheck')
            vim.notify('MISRA checks: ' .. (vim.b.disable_misra and 'off' or 'on'))
          end
        '';
        options.desc = "Toggle MISRA checks and rerun Cppcheck";
      }
    ];
    extraPackages = [
      pkgs.cppcheck
      pkgs.python3
      pkgs.hadolint
      pkgs.statix
      pkgs.checkmake
      pkgs.shellcheck
    ];
  };
}
