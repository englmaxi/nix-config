vim.opt.makeprg = "cmake --build --preset debug"

local ok, dap_helpers = pcall(require, "helpers.dap")
if ok and type(dap_helpers.add_cmake_target) == "function" then
    dap_helpers.add_cmake_target("/build/debug/", "app")
end
