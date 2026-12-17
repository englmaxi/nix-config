{inputs, ...}: {
  imports = [
    inputs.nixvim.homeModules.nixvim
    ./autocmds.nix
    ./diagnostics.nix
    ./keymap.nix
    ./options.nix
    ./style.nix
    ./plugins
  ];

  home.shellAliases.v = "nvim";

  programs.nixvim = {
    nixpkgs.source = inputs.nixpkgs;
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };
}
