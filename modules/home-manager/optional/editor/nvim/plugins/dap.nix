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
            sections = ["console" "watches" "scopes" "exceptions" "breakpoints" "threads" "repl" "disassembly"];
            controls.enabled = true;
          };
        };
      };
      dap = {
        enable = true;
        adapters = {
          executables = {
            gdb = {
              command = "${lib.getExe pkgs.gdb}";
              args = ["--interpreter=dap" "--eval-command" "set print pretty on"];
            };
            codelldb = {
              command = "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb";
            };
          };
        };
        configurations = {
          c = [
            {
              name = "Launch (CodeLLDB)";
              type = "codelldb";
              request = "launch";
              program = executable;
              cwd = "\${workspaceFolder}";
              stopOnEntry = false;
              initCommands = ["breakpoint set --name main"];
            }
            {
              name = "Launch (GDB)";
              type = "gdb";
              request = "launch";
              program = executable;
              cwd = "\${workspaceFolder}";
              stopAtBeginningOfMainSubprogram = true;
            }
            {
              name = "Select and attach to process (GDB)";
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
              name = "Attach to gdbserver :2331";
              type = "gdb";
              request = "attach";
              target = "localhost:2331";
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

    extraFiles."lua/helpers/dap.lua".text = ''
      local M = {}

      function M.has_qf_errors()
        local errors = vim.tbl_filter(function(item)
          if item.valid ~= 1 then
            return false
          end
          local t = (item.type or ""):lower()
          if t == "w" or t == "i" or t == "n" then
            return false
          end
          if item.text:match("^%s*warning:") or item.text:match("^%s*note:") then
            return false
          end
          return true
        end, vim.fn.getqflist())

        return #errors > 0
      end

      function M.add_cmake_target(exe_path, exe_name, opts)
        if type(exe_name) == "table" then
          opts = exe_name
          exe_name = nil
        end
        opts = opts or {}

        local ok, dap = pcall(require, "dap")
        if not ok then
          return
        end

        dap.configurations.c = dap.configurations.c or {}

        local label = exe_name and ("Build & Launch (" .. exe_name .. ")") or "Build & Launch"

        table.insert(dap.configurations.c, 1, vim.tbl_extend("force", {
          name = label,
          type = "codelldb",
          request = "launch",
          program = function()
            vim.cmd("silent! wall")

            local ok, err = pcall(vim.cmd, "silent make")
            if not ok then
              vim.notify(
                string.format("Build command failed (%s):\n%s", vim.o.makeprg, err),
                vim.log.levels.ERROR,
                { title = "DAP Build" }
              )
              return dap.ABORT
            end

            if M.has_qf_errors() then
              vim.cmd("cwindow")
              vim.notify("Build failed with compiler errors.", vim.log.levels.ERROR, { title = "DAP Build" })
              return dap.ABORT
            end

            if vim.v.shell_error ~= 0 then
              vim.cmd("cwindow")
              vim.notify(
                string.format("Build exited with code %d (check :copen).", vim.v.shell_error),
                vim.log.levels.ERROR,
                { title = "DAP Build" }
              )
              return dap.ABORT
            end

            if exe_name and exe_name ~= "" then
              local exe = vim.fn.getcwd() .. exe_path .. exe_name
              if vim.fn.executable(exe) == 1 then
                return exe
              end
              vim.notify("Executable not found after build: " .. exe, vim.log.levels.WARN, { title = "DAP Build" })
            end

            local picked = vim.fn.input("Path to executable: ", vim.fn.getcwd() .. exe_path, "file")
            return picked ~= "" and picked or dap.ABORT
          end,
          cwd = "''${workspaceFolder}",
          stopOnEntry = false,
          initCommands = { "breakpoint set --name main" },
        }, opts))
      end

      return M
    '';
  };
}
