{
  nix-no-parent-path = {
    language = "Nix";
    message = "Parent path components are forbidden; pass cross-scope dependencies explicitly.";
    rule.any = [
      {
        all = [
          { kind = "path_fragment"; }
          {
            inside.any = [
              { kind = "path_expression"; }
              { kind = "hpath_expression"; }
            ];
          }
          {
            any = [
              # Both component boundaries are literal slashes.
              { regex = ''/\.\./''; }
              # Only the first fragment starts at the beginning of the path.
              {
                all = [
                  { regex = ''^\.\./''; }
                  { nthChild = 1; }
                ];
              }
              # A fragment ending at interpolation is not the end of a component.
              {
                all = [
                  { regex = ''/\.\.$''; }
                  { not.precedes.kind = "interpolation"; }
                ];
              }
            ];
          }
        ];
      }
      {
        kind = "spath_expression";
        regex = ''(^<|/)\.\.(/|>$)'';
      }
    ];
  };

  nix-require-relative-path-prefix = {
    language = "Nix";
    message = "Nix path literals must start with './'.";
    rule.any = [
      {
        kind = "path_expression";
        not.regex = ''^\./'';
      }
      { kind = "hpath_expression"; }
      { kind = "spath_expression"; }
    ];
  };

  nix-no-uri-literal = {
    language = "Nix";
    message = "URI literals are forbidden; use quoted strings instead.";
    rule.kind = "uri_expression";
  };
}
