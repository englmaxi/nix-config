_: {
  programs.nixvim = {
    lsp.inlayHints.enable = true;
    diagnostic.settings = {
      severity_sort = true;
      virtual_text = {
        current_line = false;
        prefix = "󱓻 " ;
      };
      virtual_lines = {
        current_line = true;
      };
    };
    plugins.lsp = {
      enable = true;
      servers = {
        ts_ls.enable = true;
        lua_ls.enable = true;
        pyright.enable = true;
        clangd = {
          enable = true;
          cmd = let
            mkQueryDrivers = compilers: let
              roots = [
                "/usr/bin"
                "/opt/toolchains/**/bin"
                "/nix/store/*/bin"
              ];

              names =
                builtins.concatMap (compiler: [
                  compiler
                  "*-${compiler}"
                ])
                compilers;

              patterns =
                builtins.concatMap (
                  root: map (name: "${root}/${name}") names
                )
                roots;
            in
              builtins.concatStringsSep "," patterns;
          in [
            "clangd"
            "--background-index"
            "--clang-tidy"
            "--header-insertion=iwyu"
            "--completion-style=detailed"
            "--function-arg-placeholders=true"
            "--query-driver=${mkQueryDrivers ["gcc" "g++"]}"
          ];
        };
        lemminx.enable = true;
        nixd.enable = true;
        rust_analyzer = {
          enable = true;
          installRustc = false;
          installCargo = false;
        };
        qmlls = {
          enable = true;
          cmd = ["qmlls" "-E"];
        };
        neocmake.enable = true;
        dockerls.enable = true;
        docker_compose_language_service.enable = true;
        zls.enable = true;
        bashls.enable = true;
        typos_lsp.enable = true;
      };
      postConfig = ''
        vim.diagnostic.config({
          signs = {
            text = {
              [vim.diagnostic.severity.ERROR] = "",
              [vim.diagnostic.severity.WARN] = "",
              [vim.diagnostic.severity.INFO] = "󰋼",
              [vim.diagnostic.severity.HINT] = "󰌵",
            },
          },
        })
      '';
      keymaps.lspBuf = {
        # K = "hover";
        gr = "references";
        gD = "declaration";
        gd = "definition";
        gi = "implementation";
        gt = "type_definition";
      };
    };
    keymaps = [
      {
        action = ":LspClangdSwitchSourceHeader<CR>";
        key = "<leader>th";
        mode = "n";
        options.desc = "[T]oggle Source/[H]header";
      }
    ];
  };
}
