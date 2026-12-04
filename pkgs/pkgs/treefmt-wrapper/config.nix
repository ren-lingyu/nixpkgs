{ pkgs, lib, ... }: {
  enableDefaultExcludes = lib.mkForce false;

  settings = {
    excludes = lib.mkDefault [ ];
    on-unmatched = "fatal";
    formatter = {
      ast-grep = {
        command = lib.getExe pkgs.ast-grep;
        options =
          let
            # Suppression lists split on commas, so they cannot name these mandatory IDs.
            # no-suppress-all below also rejects blanket line/file suppression. Keep both:
            # an ordinary rule ID plus a second suppressible comment rule is bypassable.
            astGrepRules = lib.mapAttrsToList (
              name: rule:
              builtins.toJSON (
                rule
                // {
                  id = "${name},mandatory";
                  severity = "error";
                }
              )
            ) (import ./ast-grep-rules.nix);
          in
          [
            "scan"
            "--error=no-suppress-all"
            "--inline-rules"
            (lib.concatStringsSep "\n---\n" astGrepRules)
            "--"
          ];
        includes = [
          "*.nix"
          "**/*.nix"
        ];
        priority = 1;
      };

      gitignore-fmt = {
        command = lib.getExe pkgs.gitignore-fmt;
        includes = [
          "gitignore"
          "**/gitignore"
          ".gitignore"
          "**/.gitignore"
          "*.gitignore"
          "**/*.gitignore"
        ];
      };

      text-fmt = {
        command = lib.getExe pkgs.text-fmt;
        includes = [
          "*.txt"
          "**/*.txt"
        ];
        excludes = [
          "CMakeLists.txt"
          "**/CMakeLists.txt"
        ];
      };

      org-fmt = {
        command = lib.getExe pkgs.org-fmt;
        includes = [
          "*.org"
          "**/*.org"
        ];
      };

      lisplens = {
        command = lib.getExe pkgs.lisplens;
        options = [ "format" ];
        includes = [
          "*.scm"
          "**/*.scm"
        ];
      };

      elisp-autofmt = {
        command = lib.getExe pkgs.elisp-autofmt;
        includes = [
          "*.el"
          "**/*.el"
        ];
      };

      cabal-project-fmt = {
        command = lib.getExe pkgs.haskellPackages.cabal-fmt;
        options = [
          "--no-cabal-file"
          "--inplace"
        ];
        includes = [
          "**/cabal*.project"
          "**/cabal.project.local"
        ];
      };

      bibtex-tidy = {
        command = lib.getExe (
          pkgs.writeShellScriptBin "bibtex-tidy" ''
            # Treefmt supplies file paths even when stdin is not a terminal.
            export PRE_COMMIT=1
            exec ${lib.getExe pkgs.bibtex-tidy} "$@"
          ''
        );
        options = [
          "--modify"
          "--no-backup"
          "--space=2"
          "--align=14"
          "--blank-lines"
          "--no-sort"
          "--no-curly"
          "--no-numeric"
          "--no-escape"
          "--no-lowercase"
          "--no-remove-dupe-fields"
          "--tidy-comments"
          "--no-strip-comments"
          "--no-remove-empty-fields"
          "--no-wrap"
        ];
        includes = [
          "*.bib"
          "**/*.bib"
        ];
      };
    };
  };

  programs = {
    nixfmt = {
      enable = true;
      package = pkgs.nixfmt;
      width = 100;
      indent = 2;
      strict = true;
    };

    shfmt = {
      enable = true;
      package = pkgs.shfmt;
      indent_size = 2;
      simplify = false;
    };

    prettier = {
      enable = true;
      package = pkgs.prettier;
      settings = {
        printWidth = 100;
        tabWidth = 2;
        proseWrap = "preserve";
        endOfLine = "lf";
      };
    };

    fourmolu = {
      enable = true;
      package = pkgs.haskellPackages.fourmolu;
    };

    cabal-fmt = {
      enable = true;
      package = pkgs.haskellPackages.cabal-fmt;
    };

    xmllint = {
      enable = true;
      package = pkgs.libxml2;
    };

    ruff-format = {
      enable = true;
      package = pkgs.ruff;
      lineLength = 100;
    };

    taplo = {
      enable = true;
      package = pkgs.taplo;
    };

    clang-format = {
      enable = true;
      package = pkgs.clang-tools;
    };

    rustfmt = {
      enable = true;
      package = pkgs.rustfmt;
    };

    gofmt = {
      enable = true;
      package = pkgs.go;
    };

    stylua = {
      enable = true;
      package = pkgs.stylua;
    };

    google-java-format = {
      enable = true;
      package = pkgs.google-java-format;
    };

    ktlint = {
      enable = true;
      package = pkgs.ktlint;
    };

    zig = {
      enable = true;
      package = pkgs.zig;
    };

    fprettify = {
      enable = true;
      package = pkgs.fprettify;
    };

    typstyle = {
      enable = true;
      package = pkgs.typstyle;
      indentWidth = 2;
      lineWidth = 100;
    };

    fish_indent = {
      enable = true;
      package = pkgs.fish;
    };

    cmake-format = {
      enable = true;
      package = pkgs.cmake-format;
    };
  };
}
