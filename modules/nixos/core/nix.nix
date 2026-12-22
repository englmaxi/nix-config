{
  outputs,
  pkgs,
  ...
}: {
  nixpkgs = {
    config.allowUnfree = true;
    overlays =
      builtins.attrValues outputs.overlays
      ++ [
        (final: prev: {
          inherit
            (prev.lixPackageSets.stable)
            nixpkgs-review
            nix-eval-jobs
            nix-fast-build
            colmena
            ;
        })
      ];
  };

  nix = {
    settings = {
      experimental-features = ["nix-command" "flakes"];
      auto-optimise-store = true;
      substituters = [
        "https://hyprland.cachix.org"
        "https://nix-community.cachix.org"
        "https://cache.nixos.org/"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      ];
    };

    package = pkgs.lixPackageSets.stable.lix;

    gc = {
      automatic = false;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  system = {
    stateVersion = "24.05";
  };
}
