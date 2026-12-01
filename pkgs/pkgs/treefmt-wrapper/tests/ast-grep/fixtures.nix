{
  cases = [
    {
      name = "parent-and-prefix";
      errors = [
        "nix-no-parent-path"
        "nix-require-relative-path-prefix"
      ];
      inputs = [
        "a/../b"
        "/.."
        "~/.."
        "/\${root}/.."
        "../file"
        "../../file"
        "/../file"
        "/a/../file"
        "/a/.."
        "~/../file"
        "~/a/../file"
        "~/a/.."
        "<..>"
        "<../file>"
        "<pkg/../file>"
        "<pkg/..>"
        "../\${name}/file"
        "/a/../\${name}"
        "/a/\${name}/.."
        "~/a/../\${name}"
        "~/a/\${name}/.."
        "./a/\${../nested}/file"
        ''"''${../nested}"''
        "./a/\${let x = ../nested; in x}/file"
      ];
    }
    {
      name = "parent-only";
      errors = [ "nix-no-parent-path" ];
      inputs = [
        "./\${root}/../\${name}"
        "./a/../file"
        "./a/.."
        "./a/../../file"
        "./../\${name}"
        "./\${root}/../file"
        "./\${root}/.."
        "./\${root}/../\${name}"
      ];
    }
    {
      name = "prefix-only";
      errors = [ "nix-require-relative-path-prefix" ];
      inputs = [
        "/a/.../file"
        "~/a/a..b"
        "<pkg/.../a..b>"
        "<...>"
        "<a..b>"
        "~/a/..\${name}/file"
        "~/a/\${name}../file"
        "/a/..\${name}/file"
        "/a/\${name}../file"
        "dir/file"
        "dir/\${name}/file"
        "/file"
        "/\${name}/file"
        "~/file"
        "<nixpkgs>"
        "./a/\${/file}/b"
        "./a/\${<nixpkgs>}/b"
        ''"''${/file}"''
        ''"''${<nixpkgs>}"''
      ];
    }
    {
      name = "uri-only";
      errors = [ "nix-no-uri-literal" ];
      inputs = [
        "https://example.org/a/../file"
        "https://example.org"
        "http://example.org/a"
        "git+https://example.org/repo"
        "file:///tmp/file"
        "mailto:user@example.org"
        "scheme:value"
        ''"''${https://example.org}"''
        "{ url = https://example.org; }"
      ];
    }
    {
      name = "allowed";
      errors = [ ];
      inputs = [
        "./\${root}../\${name}"
        "./\${root}/..\${name}"
        "./file"
        "./."
        "./..."
        "./a..b"
        "./..hidden"
        "./a/..b"
        "./a/b.."
        "./a/..\${name}/file"
        "./a/\${name}../file"
        "./a/\${name}/..\${suffix}"
        "./a/\${name}..\${suffix}/file"
        "./a/.\${name}./file"
        "./a/\${name}.."
        "./a/..\${name}"
        ''./a/''${".."}/file''
        ''./a/''${"/../"}/file''
        ''"../file"''
        ''"''${"../file"}"''
        "''../file''"
        ''
          # ../file
          ./file
        ''
        "/* /a/../file */ ./file"
        ''builtins.toPath ("/a/" + "../file")''
        ''./a + "/../file"''
        ''{ "../attribute" = "../value"; }''
        "{ ... }: ./file"
        ''
          # Mention ast-grep-ignore in ordinary prose.
          ./file
        ''
        ''"ast-grep-ignore: nix-no-parent-path,mandatory"''
        "./dir/file"
        "./.hidden/..."
        "./a/\${./b}/file"
        ''./a/''${"/file"}/b''
        ''"/file"''
        ''"~/file"''
        ''"<nixpkgs>"''
        ''"dir/file"''
        ''"https://example.org/a/../b"''
        "''https://example.org <nixpkgs> /file''"
        ''
          # https://example.org
          ./file
        ''
        "/* ~/file <nixpkgs> https://example.org */ ./file"
        "x: x"
        ''{ url = "https://example.org"; }''
        ''builtins.toPath "/file"''
        ''builtins.toPath "~/file"''
      ];
    }
  ];
  suppressionCases = [
    {
      name = "parent";
      input = "../bad";
      errors = [
        "nix-no-parent-path"
        "nix-require-relative-path-prefix"
      ];
    }
    {
      name = "prefix";
      input = "/file";
      errors = [ "nix-require-relative-path-prefix" ];
    }
    {
      name = "uri";
      input = "https://example.org";
      errors = [ "nix-no-uri-literal" ];
    }
  ];
}
