''
  import json
  import os
  import re
  from pathlib import Path
  import subprocess
  import sys
  import tempfile

  formatter, ast_grep, fixture_file, output = sys.argv[1:]
  fixtures = json.loads(Path(fixture_file).read_text(encoding="utf-8"))
  results = {}

  def require(condition, message):
      if not condition:
          raise AssertionError(message)

  def snapshot(root):
      return {
          str(path.relative_to(root)): (path.read_bytes(), path.stat().st_mode,
                                       path.stat().st_ino, path.stat().st_mtime_ns)
          for path in root.rglob("*") if path.is_file()
      }

  def invoke(root, errors, all_formatters=False):
      args = [formatter, "--tree-root", str(root), "--walk", "filesystem", "--no-cache"]
      if not all_formatters:
          args += ["--formatters", "ast-grep", "--on-unmatched", "info"]
      env = os.environ.copy()
      env.pop("PRE_COMMIT", None)
      proc = subprocess.run(args, cwd=root, env=env, stdin=subprocess.DEVNULL,
                            capture_output=True, text=True, timeout=30)
      diagnostic = proc.stdout + proc.stderr
      require((proc.returncode == 0) == (not errors),
              f"exit={proc.returncode}\n{diagnostic}")
      expected = {name if name == "no-suppress-all" else name + ",mandatory" for name in errors}
      actual = set(re.findall(r"error\[([^\]]+)\]", diagnostic))
      require(actual == expected,
              f"expected diagnostics {expected}, got {actual}\n{diagnostic}")
      return diagnostic

  def parse(path):
      # Guard fixtures against silently testing tree-sitter error recovery.
      proc = subprocess.run([ast_grep, "run", "--lang", "nix", "--kind", "ERROR",
                             "--json=compact", str(path)],
                            stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=5)
      require(proc.returncode == 1 and json.loads(proc.stdout) == [],
              f"invalid fixture {path}: {proc.stdout} {proc.stderr}")

  def check(root, code, errors, all_formatters=False, expected_output=None):
      path = root / "input.nix"
      path.write_text(code + "\n", encoding="utf-8")
      parse(path)
      before = snapshot(root)
      diagnostic = invoke(root, errors, all_formatters)
      after = snapshot(root)
      if expected_output is None:
          require(after == before, "checker changed file bytes, metadata or file set")
      else:
          # The full pipeline validates the output of earlier source formatters.
          # Nixfmt may normalize literals before ast-grep sees the source.
          require(path.read_text(encoding="utf-8") == expected_output, "unexpected nixfmt output")
          require(after.keys() == before.keys(), "formatting changed file set")
      return diagnostic

  def test(name, action):
      try:
          with tempfile.TemporaryDirectory(prefix="ast-grep-", dir=".") as directory:
              action(Path(directory).resolve())
          results[name] = True
      except Exception as error:
          results[name] = False
          print(f"FAIL {name}: {error}", file=sys.stderr)

  for group in fixtures["cases"]:
      for index, code in enumerate(group["inputs"]):
          test(f"{group['name']}-{index}",
               lambda root, code=code, errors=group["errors"]: check(root, code, errors))

  all_ids = ["nix-no-parent-path", "nix-require-relative-path-prefix", "nix-no-uri-literal"]
  for case in fixtures["suppressionCases"]:
      directives = [
          ("ast-grep-ignore", ["no-suppress-all"]),
          ("ast-grep-ignore:", case["errors"]),
          ("ast-grep-ignore: " + ",".join(all_ids), case["errors"]),
          ("ast-grep-ignore: " + ",".join(name + ",mandatory" for name in all_ids), case["errors"]),
          ("ast-grep-ignore: no-suppress-all,unused-suppression," +
           ",".join(name + ",mandatory" for name in all_ids), case["errors"]),
      ]
      for name in case["errors"]:
          directives += [("ast-grep-ignore: " + name, case["errors"]),
                         ("ast-grep-ignore: " + name + ",mandatory", case["errors"])]
      for index, (directive, errors) in enumerate(directives):
          for style, template in {
              "preceding": "# {directive}\n{input}",
              "trailing": "{input} # {directive}",
              "file": "# {directive}\n\n{input}",
              "block": "/* {directive} */\n{input}",
              "block-file": "/* {directive} */\n\n{input}",
          }.items():
              code = template.format(directive=directive, input=case["input"])
              test(f"suppression-{case['name']}-{index}-{style}",
                   lambda root, code=code, errors=errors: check(root, code, errors))

  def batch(root):
      names = ["root.nix", "nested/input.nix", "space name.nix", "中文/input.nix", "-name.nix"]
      for name in names:
          path = root / name
          path.parent.mkdir(parents=True, exist_ok=True)
          path.write_text("../bad\n", encoding="utf-8")
      # Non-Nix files must not be checked or formatted by the ast-grep entry.
      (root / "ignored.txt").write_text("../bad", encoding="utf-8")
      before = snapshot(root)
      diagnostic = invoke(root, ["nix-no-parent-path", "nix-require-relative-path-prefix"])
      for name in names:
          require(Path(name).name in diagnostic, f"file not diagnosed: {name}\n{diagnostic}")
      require(snapshot(root) == before, "batch changed files")

  test("paths-and-batching", batch)
  test("blanket-on-valid", lambda root: check(root, "# ast-grep-ignore\n\n./good", ["no-suppress-all"]))
  test("nixfmt-and-ast-grep-invalid", lambda root: check(root, "../bad", ["nix-no-parent-path", "nix-require-relative-path-prefix"], True))
  test("nixfmt-and-ast-grep-valid", lambda root: check(root, "./good", [], True))

  test("nixfmt-and-ast-grep-bare-path", lambda root: check(root, "dir/file", ["nix-require-relative-path-prefix"], True))
  test("nixfmt-and-ast-grep-prefix", lambda root: check(root, "/file", ["nix-require-relative-path-prefix"], True))
  test("nixfmt-and-ast-grep-uri", lambda root: check(root, "https://example.org", [], True,
             expected_output='"https://example.org"\n'))

  Path(output).write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
  print(f"ast-grep regressions: {sum(results.values())}/{len(results)} passed")
  sys.exit(0 if all(results.values()) else 1)
''
