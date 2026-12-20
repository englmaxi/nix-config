{inputs, ...}: let
  userName = baseNameOf (toString ./.);
in {
  imports = [
    # core
    ../../modules/home-manager/core

    # optional
    ../../modules/home-manager/optional/browser/firefox.nix
    ../../modules/home-manager/optional/calibre.nix
    ../../modules/home-manager/optional/desktop/hyprland
    ../../modules/home-manager/optional/editor/nvim
    ../../modules/home-manager/optional/editor/vscode.nix
    ../../modules/home-manager/optional/extra-gui.nix
    ../../modules/home-manager/optional/impermanence.nix
    ../../modules/home-manager/optional/megasync.nix
    ../../modules/home-manager/optional/games/minecraft.nix
    ../../modules/home-manager/optional/games/steam.nix
    ../../modules/home-manager/optional/obsidian.nix
    ../../modules/home-manager/optional/prusa-slicer.nix
    ../../modules/home-manager/optional/podman.nix
    ../../modules/home-manager/optional/sops.nix
    ../../modules/home-manager/optional/spotify.nix
    # ../../modules/home-manager/optional/social/discord.nix
    ../../modules/home-manager/optional/terminal/kitty.nix
  ];

  modules.home-manager = {
    core = {
      git = {
        userName = "englmaxi";
        email = inputs.secrets.personal.config.git.email;
        signingKey = "id_lori";
      };
      user-dirs = {
        createDirs = true;
        shortNames = true;
      };
      nh.flake = "/home/${userName}/git/nix-config";
    };
    optional.desktop.hyprland = let
      mainMonitor = "DP-2";
    in {
      inherit mainMonitor;
      monitors = [
        {
          output = mainMonitor;
          mode = "highrr";
        }
        {
          output = "HDMI-A-3";
          mode = "highres";
          position = "3440x-270";
          transform = 1;
        }
      ];
    };
  };

  home = {
    username = userName;
    homeDirectory = "/home/${userName}";
  };
}
