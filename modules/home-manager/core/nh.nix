{
  config,
  lib,
  ...
}: {
  options.modules.home-manager.core.nh = {
    flake = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Flake path used by nh.";
    };
  };
  config.programs.nh = let
    cfg = config.modules.home-manager.core.nh;
  in {
    enable = true;
    inherit (cfg) flake;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep 5 --keep-since 3d";
    };
  };
}
