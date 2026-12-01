{
  inputs = {
    nixpkgs = {
      url = "git+https://github.com/NixOS/nixpkgs.git?ref=refs/heads/nixpkgs-unstable&shallow=1";
    };
    flake-parts = {
      url = "git+https://github.com/hercules-ci/flake-parts.git?ref=refs/heads/main&shallow=1";
    };
    treefmt-nix = {
      url = "git+https://github.com/numtide/treefmt-nix.git?ref=refs/heads/main&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    elisp-autofmt = {
      url = "git+https://github.com/emacsmirror/elisp-autofmt.git?ref=refs/heads/master&shallow=1";
      flake = false;
    };
    lisplens = {
      url = "git+https://github.com/rigortype/lisplens.git?ref=refs/tags/v0.6.0&shallow=1";
      flake = false;
    };
  };

  outputs =
    { self, ... }@inputs:
    let
      llib = import ./lib { lib = inputs.nixpkgs.lib; };
      lpkgs = import ./pkgs {
        llib = { inherit (llib) packages; };
        sources = { inherit (inputs) elisp-autofmt lisplens; };
        treefmt-nix-lib = inputs.treefmt-nix.lib;
      };
    in
    {
      lib = {
        inherit (llib)
          mergeAttrsRecursive
          mkOverlays
          packages
          tests
          ;
        mkFlake =
          nixpkgs: argsFun: module:
          llib._makeMkFlake {
            inherit nixpkgs argsFun module;

            flakePartsMkFlake = inputs.flake-parts.lib.mkFlake;

            overlays = [ lpkgs.overlays.treefmt ];

            modules = [
              inputs.treefmt-nix.flakeModule
              ({ lib, moduleLocation, ... }: {
                config.perSystem = { pkgs, ... }: {
                  treefmt = {
                    imports = pkgs.treefmt-wrapper.passthru.imports;
                    flakeFormatter = true;
                    flakeCheck = lib.mkDefault true;
                    projectRootFile = builtins.baseNameOf (builtins.toString moduleLocation);
                  };
                };
              })
            ];
          };
      };

      inherit (lpkgs) overlays;
    };
}
