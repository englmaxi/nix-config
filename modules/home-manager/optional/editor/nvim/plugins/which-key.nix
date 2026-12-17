_: {
  programs.nixvim.plugins.which-key = {
    enable = true;
    settings = {
      delay = 200;
      spec = let
        group = key: name: {
          __unkeyed = key;
          group = name;
        };
      in [
        (group "<leader>b" "Buffers")
        (group "<leader>c" "Code")
        (group "<leader>d" "Debug")
        (group "<leader>f" "Format")
        (group "<leader>g" "Git")
        (group "<leader>gx" "Resolve conflict")
        (group "<leader>l" "Location list")
        (group "<leader>p" "Project")
        (group "<leader>q" "Quickfix and build")
        (group "<leader>s" "Search")
        (group "<leader>t" "Toggles")
        (group "<leader>w" "Windows")
        (group "<leader>y" "Copy paths")
        (group "<leader>-" "File manager")
        (group "gs" "Surround")
      ];
    };
  };
}
