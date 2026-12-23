{
  description = "C Template";

  inputs = {
    nixpkgs.url = "nixpkgs";
    systems.url = "github:nix-systems/x86_64-linux";
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      pname = "app"; # package name
      version = "0.0.1";
      src = ./.;
      buildInputs = with pkgs; [
        # library dependencies
      ];
      nativeBuildInputs = with pkgs; [
        # build dependencies
        cmake
        pkg-config
        clang-tools
        ninja
      ];

      manPackages = with pkgs; [
        man-pages
        man-pages-posix
        glibcInfo
      ];
    in {
      devShells.default = pkgs.mkShell {
        inherit buildInputs nativeBuildInputs;
        hardeningDisable = ["fortify"];

        packages = manPackages;

        shellHook = ''
          export MANPATH="${pkgs.lib.makeSearchPath "share/man" manPackages}:''${MANPATH:-}"
        '';
      };

      packages.default = pkgs.stdenv.mkDerivation {
        inherit buildInputs nativeBuildInputs pname version src;
      };
    });
}
