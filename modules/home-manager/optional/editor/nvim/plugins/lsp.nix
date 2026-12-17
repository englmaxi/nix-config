_: {
  programs.nixvim = {
    lsp.inlayHints.enable = true;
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
      keymaps.lspBuf = {
        gD = "declaration";
        gd = "definition";
      };
    };
    keymaps = let
      code = key: cmd: desc: {
        mode = "n";
        key = "<leader>c${key}";
        action = "<cmd>${cmd}<cr>";
        options.desc = desc;
      };
    in [
      (code "h" "LspClangdSwitchSourceHeader" "Switch between source and header")
      (code "H" "vsplit<cr><cmd>LspClangdSwitchSourceHeader" "Switch source and header in vertical split")
      (code "I" "LspClangdShowSymbolInfo" "Show Clang symbol information")
      (code "L" "checkhealth vim.lsp" "Show LSP information")
      (code "R" "lsp restart" "Restart language servers")
      {
        mode = "n";
        key = "<leader>ti";
        action.__raw = ''
          function()
            local hints = vim.lsp.inlay_hint
            local filter = { bufnr = 0 }
            hints.enable(not hints.is_enabled(filter), filter)
          end
        '';
        options.desc = "Toggle inlay hints";
      }
    ];
  };
}
