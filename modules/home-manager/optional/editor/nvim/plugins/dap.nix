{
  lib,
  pkgs,
  ...
}: let
  executable.__raw = ''
    function()
      local path = vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
      return path ~= "" and path or require('dap').ABORT
    end
  '';
in {
  programs.nixvim = {
    plugins = {
      dap-disasm = {
        enable = true;
        settings = {
          dapview_register = true;
        };
        luaConfig.pre = ''require("dap-view")'';
      };
      dap-view = {
        enable = true;
        settings = {
          virtual_text.enabled = true;
          auto_toggle = true;
          winbar = {
            sections = ["watches" "scopes" "exceptions" "breakpoints" "threads" "repl" "disassembly"];
            controls.enabled = true;
          };
        };
      };
      dap = {
        enable = true;
        adapters = {
          executables.gdb = {
            command = "${lib.getExe pkgs.gdb}";
            args = ["--interpreter=dap" "--eval-command" "set print pretty on"];
          };
        };
        configurations = {
          c = [
            {
              name = "Launch";
              type = "gdb";
              request = "launch";
              program = executable;
              cwd = "\${workspaceFolder}";
              stopAtBeginningOfMainSubprogram = true;
            }
            {
              name = "Select and attach to process";
              type = "gdb";
              request = "attach";
              program = executable;
              pid.__raw = ''
                function()
                  local name = vim.fn.input('Executable name (filter): ')
                  return require("dap.utils").pick_process({ filter = name })
                end
              '';
              cwd = "\${workspaceFolder}";
            }
            {
              name = "Attach to gdbserver :1234";
              type = "gdb";
              request = "attach";
              target = "localhost:1234";
              program = executable;
              cwd = "\${workspaceFolder}";
            }
          ];
        };
      };
    };
    keymaps = let
      bind = keys: action: desc:
        map (key: {
          inherit key;
          mode = "n";
          action.__raw = action;
          options.desc = desc;
        }) (lib.toList keys);
      dap = keys: method: bind keys "require('dap').${method}";
    in
      builtins.concatLists [
        (dap ["<F4>" "<leader>dt"] "terminate" "Stop debugging")
        (dap ["<F5>" "<leader>dc"] "continue" "Start or continue debugging")
        (dap "<F6>" "pause" "Pause debugging")
        (dap "<F10>" "step_over" "Step over")
        (dap "<F11>" "step_into" "Step into")
        (dap "<F12>" "step_out" "Step out")
        (dap "<leader>db" "toggle_breakpoint" "Toggle breakpoint")
        (bind "<leader>dB" ''
          function()
            vim.ui.input({ prompt = 'Breakpoint condition: ' }, function(condition)
              if condition and condition ~= "" then
                require('dap').set_breakpoint(condition)
              end
            end)
          end
        '' "Set conditional breakpoint")
        (bind "<leader>dd" "require('dap-view').toggle" "Toggle debug view")
        (bind "<leader>de" ''
          function()
            vim.ui.input({ prompt = 'Expression: ' }, function(expr)
              if expr and expr ~= "" then
                require('dap-view').hover(expr)
              end
            end)
          end
        '' "Evaluate expression")
        (bind "<leader>dh" "require('dap-view').hover" "Inspect variable under cursor")
        (dap "<leader>dl" "run_last" "Run last debug configuration")
        (dap "<leader>dr" "restart" "Restart debugging")
        (dap "<leader>dR" "repl.open" "Open debug REPL")
        (dap "<leader>du" "run_to_cursor" "Run to cursor")
        (bind "<leader>dw" "require('dap-view').add_expr" "Watch expression under cursor")
        (dap "<leader>dx" "clear_breakpoints" "Clear all breakpoints")
      ];
  };
}
