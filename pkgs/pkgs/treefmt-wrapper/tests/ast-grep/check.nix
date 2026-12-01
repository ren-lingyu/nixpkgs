{ pkgs, treefmt-wrapper }:
let
  runner = pkgs.writeText "ast-grep-regressions.py" (import ./runner.nix);
  fixtures = pkgs.writeText "ast-grep-fixtures.json" (builtins.toJSON (import ./fixtures.nix));
in
pkgs.runCommand "treefmt-wrapper-ast-grep-regressions" { } ''
  ${pkgs.python3}/bin/python ${runner} ${treefmt-wrapper}/bin/treefmt ${pkgs.lib.getExe pkgs.ast-grep} ${fixtures} "$out"
''
