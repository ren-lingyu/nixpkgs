{ }: final: prev: {
  mkOverlays = final.callPackage (
    {
      lib,
      llib,
      mkResultCheck,
    }:
    mkResultCheck "mkOverlays" (import ./cases.nix { inherit lib llib; })
  ) { };
}
