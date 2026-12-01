{
  sources,
  llib,
  treefmt-nix-lib,
}:
{
  overlays = llib.packages.mkOverlays {
    root = ./.;
    overlayFile = "overlay.nix";
    groups = {
      treefmt = {
        include = [
          "elisp-autofmt"
          "gitignore-fmt"
          "lisplens"
          "org-fmt"
          "text-fmt"
          "treefmt-wrapper"
        ];
      };

      legacy = {
        export = true;
      };
    };
    extraArgs = { inherit sources treefmt-nix-lib; };
  };
}
