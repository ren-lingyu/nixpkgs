# Current project state

## ast-grep source constraints: committed and validated

The owner requested AST source constraints in the existing treefmt pipeline,
then added two rules to the original parent-path check and requested test/document
synchronization. Current internal ast-grep-rules.nix defines:
- nix-no-parent-path: forbid explicit complete .. components in Nix path literals,
  respecting interpolation boundaries; check real nested Nix expressions but do
  not evaluate string/dynamic values.
- nix-require-relative-path-prefix: require every path literal to start ./;
  reject bare relative, absolute, home-relative and lookup paths even without .. .
- nix-no-uri-literal: reject bare URI expressions; quoted strings remain allowed.

Final adopted pipeline policy: format source first, then check the normalized
source. Keep ast-grep priority=1 after nixfmt. The owner explicitly reconsidered
a temporary pre-scan choice; do not restore priority=-1 or implement fail-fast/
rollback behavior. Selecting only ast-grep checks input unchanged and rejects a
bare URI. The full pipeline lets nixfmt quote that URI, then successfully checks
the resulting string. Still-invalid paths fail after formatting. Treefmt may run
other formatters even after diagnostics; AST rules themselves provide no fixes.

Shared configuration lives in pkgs/pkgs/treefmt-wrapper/config.nix, not retired
pkgs/modules. astGrepRules is scoped to formatter.ast-grep.options near its use,
per owner preference. Import the internal attrset collection, add severity=error
and comma-bearing ,mandatory IDs, serialize each rule with builtins.toJSON, join
JSON documents for --inline-rules and pass trailing -- before filenames. No new
runtime checker/config file or downstream public configuration API. Locked
ast-grep 0.51.2 has no suppression-disable flag: comma-bearing IDs cannot be named
by comma-separated suppression lists, while --error=no-suppress-all rejects
blanket line/file suppression. Both are regression-tested for every rule.

AST probes confirmed path_expression/hpath_expression contain path_fragment and
interpolation siblings, while lookup paths are spath_expression. Parent-component
regexes use first/last sibling boundaries, not interpolation as known slash/end.
Regexes and complex quoted/multiline/interpolated fixture strings use Nix indented
strings for readable escaping (nixfmt may simplify ordinary strings).

Tests are package-owned under treefmt-wrapper/tests/ast-grep. The package exposes
passthru.tests.ast-grep; tests/suites/ast-grep selects that derivation and the
expected check-name list includes it. Root scope arguments, existing BibTeX suite
and independent mkChecks API acceptance remain intact. The initial parent-only
suite passed 110 cases. The expanded suite now freshly passes 227/227 on
x86_64-linux: fixtures declare exact expected rule-ID sets (including simultaneous
parent/prefix violations), independent ERROR-node checks ensure syntactic validity,
and every rule faces blanket/targeted suppression in preceding/trailing/block/
file comments. Cases cover interpolation boundaries, nested paths/URIs, bare versus
quoted URI forms, legal names/strings/comments/dynamic values and multi-file names.
Scanner-only tests require unchanged bytes/mode/inode/mtime/file sets. Integration
cases exercise ast-grep with nixfmt, including successful URI quoting before scan.

Full nix flake check --no-write-lock-file -L passes on the final snapshot; existing
BibTeX regressions freshly pass 10/10 with the expanded wrapper. Other systems
were skipped, unrelated checks may reuse cache, and the last full check reused
the already-passed ast-grep test output. Scoped formatting of final four files
changed none. Whole-snapshot formatting traversed 184 files, processed 180 and
reported one changed file, but subsequent comparisons found no content difference
from the project. Do not claim whole-repository zero changes from that log.
All 184 source paths, bytes and modes match tmp/ast-grep-source; diff --check passes.
Validation ran before the owner's project commit; no agent-executed project
commit, post-commit runtime rerun or lockfile update is claimed.

README/CHANGELOG describe all three rules, format-then-check behavior, scanner
immutability, native regressions and unchanged public-interface boundaries.
The existing noncanonical CHANGELOG header and TODO version state/time remain
untouched, per the previously deferred header synchronization.
The owner first staged the initial feature, then subsequently staged all ten
final implementation/test/document paths and requested a commit message. Reviewed
the complete staged diff (473 additions, three deletions); it is coherent as one
shared formatter feature and staged whitespace checks pass. All ten staged files
match the validated snapshot; no unstaged project changes remain. tmp/commit.md
contains `feat(treefmt): enforce Nix source constraints with ast-grep`, with
Chinese bullets for integration/order, three rules, mandatory diagnostics,
package-owned mkChecks regressions and README/CHANGELOG synchronization. At the
owner's request, refined the path bullet to explicitly prohibit lookup, absolute
and home-relative literals in addition to requiring ./ for relative literals.
Lookup/home paths have dedicated spath_expression/hpath_expression nodes;
absolute and ordinary relative paths share path_expression, distinguished by
their literal prefix rather than a separate absolute-path AST kind.

The owner committed all ten files under the prepared title/body. Read-only
verification confirms the complete committed tree's 184 paths, bytes and modes
match the validated snapshot exactly. Project worktree is clean. No project
staging/unstaging or commit was performed by the agent during this follow-up.
Implementation, documentation, review and commit verification are complete;
await the next objective. Tests ran before commit against identical content,
not after; no additional runtime rerun was needed solely to verify the commit.

## Patched Nix workaround: removed, validated and committed

The owner requested removing the nix-flake-patched packaging, default devShell
and tests because builtins.getFlake now avoids the nested path subflake setup.
This is retirement of the workaround, not evidence that its upstream bugs are
fixed. Worktree was clean at task start. Removed the six package/patch/test files
under pkgs/pkgs/nix-flake-patched plus its suite entry; removed root packages.nix
alias and check argument, tests/default argument and expected check, private
release input and package constructor forwarding, nix overlay group and default
mkFlake devShell. Default formatter overlay and getFlake loading remain intact.
README and open initial-release Added content were synchronized, preserving the
Nix 2.35/path-valued-getFlake evaluator requirement and release state/header.
No generic formatter patch exclusions or file-tracking rules were removed:
elisp-autofmt still uses a patch. Independent test assembly fixtures are untouched.

The owner authorized repeated lock regeneration, scoped formatting and full
flake check. The initial lock command used unsupported --flake and failed without
writing; local help confirmed the positional flake-url interface. With explicit
corrected-command authorization, timeout 120s nix flake lock path:./pkgs succeeded.
The private lock pruned the Nix release and its exclusive transitive graph,
renaming retained nixpkgs_2 to nixpkgs. Direct data comparison confirms all six
retained dependency nodes are unchanged modulo that name; root flake.lock is
byte-identical to HEAD. No remaining source/documentation/lock references to the
removed package, input, devShell or overlay group were found in the project.

Scoped nix fmt over flake.nix, pkgs/flake.nix, pkgs/pkgs/default.nix,
tests/default.nix, README.org and CHANGELOG.org passed (six formatted, zero
changed). Full nix flake check --no-write-lock-file -L passed on x86_64-linux;
incompatible systems were omitted. The nix-flake-patched check is absent; remaining
test derivations match the previous checked state and reused cache. One fresh
treefmt-check derivation built, traversed 179 files, processed 175 and reported
one sandbox formatting change while passing. Do not claim whole-repository zero
formatting changes: only the six scoped worktree targets had zero changes, and
the sandbox change was not synchronized back or identified. No unrelated
formatting repair was attempted. git diff --check passed.

The owner staged and committed the fourteen changes as
`chore(nix-flake-patched): remove the obsolete workaround`. This classification
reflects retirement of an obsolete workaround; build(flake) was rejected because
packaging mechanics were not the primary semantic purpose and flake was too
broad a scope. The final message names pkgs/flake.nix directly for the removed
input. Read-only inspection confirms the seven modified file blobs/modes and
seven deletions match the reviewed staged change, with no other changed paths.
Project status is clean. No project staging/commit or post-commit runtime rerun
was performed by the agent. No implementation or validation work remains for
this task; the sandbox formatting observation above is still unresolved and
must not be represented as worktree formatting changes. Historical workaround
descriptions below are superseded for the current project by this removal;
their prior evidence is retained as history.

## Generic mkOverlays exposure: committed and validated

The owner approved the small change summarized in conversation. Filesystem lib
now inherits mkOverlays directly from overlayTree; private and root flake libs
explicitly forward mkOverlays, removing the library overlays namespace. The
overlays suite directory is renamed mkOverlays, including its fixtures; nine
calls, suite/report/diagnostic names and the expected check name are updated.
Read-only comparison of all 30 moved files against the pre-change baseline confirmed only those
expected text changes, with identical fixtures and assertions. README documents
the generic public function, its arguments and domain-layer relationship;
CHANGELOG adds lib.mkOverlays to the open initial-release Added section. No
aggregation algorithm, package/test implementation, root overlay output or
selector API changed. No project staging was performed. git diff --check passed.

Validation uses tmp/mk-overlays-source, a full source copy including the
untracked renamed suite, so Git flake filtering does not omit it. The owner
authorized repeated scoped formatting, full flake check and export evaluation
there, each with timeout 120s. Export evaluation passed: filesystem lib, private
subflake lib and root lib all expose a function mkOverlays and no overlays
namespace; root names are mergeAttrsRecursive, mkFlake, mkOverlays, packages,
tests. Formatting timed out fetching Emacs/Prettier before processing files.
Full flake check evaluated the new mkOverlays report and all x86_64-linux checks
successfully, then timed out while fetching build dependencies (exit 124).
Neither 120s command completed; no assertion failure was reported.
All 186 snapshot files matched worktree bytes after the first timeout. Requested
permission to retry those two commands once with 600s limits; the owner approved
and subsequently authorized deciding further timeout increases/retries for this
task without asking again. The 600s formatting retry completed successfully:
eight files formatted, zero changed. All 186 snapshot files still match the
project, so no formatting synchronization was needed. git diff --check passed.

The owner staged all changes and manually completed initial worktree formatting
and full check, then explicitly requested one final run of each by the agent.
Executed timeout 600s nix fmt and timeout 600s nix flake check
--no-write-lock-file -L directly in the project worktree. Both exited zero:
formatter traversed 186 files, emitted 181, formatted zero and changed zero;
flake check evaluated the renamed mkOverlays check plus all expected checks,
reported running 0 flake checks and all checks passed. This final run reused
cached results; it is not a claim of fresh test execution. Only x86_64-linux
was checked; incompatible systems were omitted. git diff --check passed and
git diff --name-only was empty afterward. No lockfile, project source or index
change was introduced by final validation. Independent mkChecks assembly tests
and all existing case assertions remain unchanged.

The owner committed the implementation, documentation and suite rename as
`feat(lib): expose generic directory-based mkOverlays`. A read-only tree comparison
confirmed all 186 paths, file modes and object IDs match the reviewed index
snapshot exactly; project status is clean. No post-commit runtime rerun was
needed or performed: the final validation above used the same content. The agent
did not stage or commit project files. This task has no pending implementation
or validation work. The old isolated source snapshot is no longer needed for
current checks and must be refreshed before reuse after further edits. No new
tests or broader validation are needed unless changes or failures justify them.

### Inspection baseline and rationale

The owner wants downstream projects to build their own domain-specific helpers
from the overlay mechanism shared by packages and tests, and requested inspection
only. Current clean project sources already define llib.overlays.mkOverlays in
pkgs/lib/default.nix and forward it through the private subflake's lib. Root
flake.lib explicitly forwards mkFlake, mergeAttrsRecursive, packages and tests,
but omits overlays. The generic signature is root, overlayFile, optional
implicitOverlays and extraArgs; results are named standard final: prev overlays.
packages and tests actually share discoverTree/mkOverlaysFromTree internally,
rather than calling the public-shaped mkOverlays wrapper directly. Packages adds
domain rules, groups and directory-based export; tests builds its own fixed
point and extracts checks. Neither behavior needs changing just to expose the
generic wrapper. Namespace aggregation can require a scope with newScope.

The owner clarified the intended layering: packages.mkOverlays organizes package
sets, tests.mkChecks organizes checks, and generic mkOverlays constructs overlay
extensions from directories. They prefer removing the llib.overlays namespace
and exposing llib.mkOverlays directly. This supersedes the agent's initial
lib.overlays.mkOverlays forwarding recommendation. Keep tree descriptors/selectors internal, document constructor and
implicit-rule semantics, and verify the root export boundary when implementing.
No new selector/tree API, package group semantics or test assembly changes are
implied. The initial review changed no project files and ran no Nix command. Older
public-interface notes describe the existing boundary, which this request would
extend once implemented; no compatibility commitment has been requested.

## BibTeX formatting and golden regressions: committed

The owner approved implementation of the no-consumer-dependency regression plan.
treefmt-wrapper/tests now contains check.nix, fixtures.nix and runner.nix. Eight
fixed UTF-8 input/expected pairs were copied from the observed native experiment's
original-bib and formatted-bib outputs, after verifying all before/after native
predicates in its summary. Expected output is static Nix data, not generated by
the test. The suite does not read tmp/, archives or another repository at runtime.
No TeXmacs/org-texmacs or Emacs test driver was added.

The package merges passthru.tests.bibtex using overrideAttrs' final.finalPackage,
preserving existing passthru/tests/imports and avoiding a package build self-cycle.
The treefmt-wrapper suite selects prev.treefmt-wrapper.tests.bibtex. Root flake
and tests/default.nix pass the wrapper explicitly and add the expected check name;
independent mkChecks API assembly tests are unchanged. No formatter settings,
lockfile or project index changes were made by the agent.

Ten named checks cover eight golden outputs and second-pass byte equality, one
root/nested/space/Chinese-name multi-file batch, and one invalid whitespace-key
case requiring a nonzero exit and unchanged input. Each call uses actual treefmt,
filesystem walking, no cache and DEVNULL stdin, removing external PRE_COMMIT so
the launcher workaround remains tested. File-set comparisons catch backup files.
Failures report case/stage, exit/stdout/stderr and output diffs; success writes JSON.

The owner authorized repeated scoped formatting, targeted build and full flake
check within tmp/bibtex-tests-source. This source snapshot includes four then-
untracked test files without staging. Scoped formatting was synchronized back
only to the package definition; all 182 snapshot files then matched worktree
bytes. New regressions freshly executed and passed 10/10 on x86_64-linux.
Full flake check also passed and discovered the new check; unrelated checks may
reuse cache. Treefmt processed 178 of 182 files, reporting one changed file in its
build sandbox while the check passed. No project source rewriting by that check
is claimed. Other incompatible systems were skipped. git diff --check passed.

The owner subsequently staged the implementation and requested documentation
synchronization. README now describes BibTeX settings, normalization limits,
the package-local passthru test and flake check entry, ten checks and their lack
of consumer/runtime experiment dependencies. CHANGELOG's open 0.1.0 Added entry
under lib.mkFlake / Treefmt integration records the new formatter capability;
test implementation details stay in README. Header synchronization remains
explicitly deferred and no release state/time was changed. These edits describe
the verified current implementation, not HEAD alone. Documentation passed
git diff --check; no new runtime or formatting command was run for these edits.
The owner committed all ten implementation/test/documentation files as
`feat(treefmt): add BibTeX formatting with regression checks`. Read-only inspection
confirmed the commit scope and a clean project worktree. No project staging or
commit was performed by the agent. No post-commit runtime revalidation is claimed;
the successful checks above predate the final documentation edits. No pending
implementation work remains for this task. The regression suite freezes previously
accepted outputs, not a proof of arbitrary consumer compatibility.

## Isolated native BibTeX experiment: historical evidence for the adopted fixtures

The owner requested a real isolated flake experiment to determine whether native
TeXmacs acceptance tests have discriminating value, then authorized autonomous
commands within that experiment directory. Created only
tmp/bibtex-native-experiment/{flake.nix,check.nix,probe.scm,run.py,complex.bib} and
its reports. The flake uses the project Git flake input's locked Nixpkgs and actual
treefmt-wrapper. A 120s nix build with --no-write-lock-file and --no-link completed;
no root or experiment lockfile was changed. TeXmacs 2.1.5 was fetched from the
binary cache (39.8 MiB download, 97.5 MiB unpacked). No org-texmacs dependency,
worker or test driver was used. No formal test wiring or project source changed.

Three isolated headless TeXmacs processes captured original, formatted and control
observations: 25 parse calls and 75 plain/alpha/abbrv bibliography-format calls.
All eight positive groups (basic, UTF-8, math, strings, multiline, duplicate/empty
fields, crossref, complex nine-key fixture) retained exact expected key multisets,
bibitem counts and expected citation labels before/after formatting. Formatter
idempotence also passed. The build records observations rather than asserting
malformed controls must fail; successful build is not strict validity proof.

Controls establish limits: plain text can return a document, but expected-key
checks detect that it contains no entries. Entry removal, key renaming and key
duplication are caught by expected keys/items/labels. Missing closing braces and
missing equals signs are recovered and still yield all expected keys/items/labels.
For missing equals, native output retains an entry with no fields and emits only
its bibliography item/label. Some malformed controls log convert-error while
returning successfully; missing-brace recovery also defeats simple diagnostic
scanning. Empty title remains accepted, as expected for a non-semantic predicate.

Conclusion: a small native test has real bounded value as citation/entry
availability regression coverage, not a syntax validator or semantic preservation
proof. A fixed-key probe plus at least one native style is reasonable; three styles
add style-path coverage but are not independent syntax checks. No full org-texmacs
export/PDF guarantee is claimed. Keep generic formatter tests separate and await
owner decision before adding permanent passthru.tests/flake checks.
At the owner's explicit request, selected original experiment evidence is now
archived under archive/2026-11-11T17-57-26Z--59836d4; read its MANIFEST.md for
selection, source mapping, provenance and limits. The snapshot retains scripts,
fixture, report, summary, the staged uncommitted formatter configuration, four
small native recovery outputs and a marked diagnostic excerpt. It contains 13
evidence files totaling 27,806 bytes, each source copy verified byte for byte;
the manifest records SHA-256 values. No full logs, dependencies or build artifacts
were captured. This is immutable historical evidence, not executable instructions
or an adopted permanent test suite. Original tmp artifacts remain for convenience.
The original config.nix change remains staged by the owner. Earlier static-only
and draft limits below describe the preceding phase and are superseded by the
specific native experiment evidence above.

## BibTeX treefmt integration: implemented and verified; not committed

The owner committed the preceding README/CHANGELOG synchronization under
`docs(treefmt): document mkFlake formatter support for package builds`.
Read-only inspection confirms a document-only commit with the intended packaging
path, separate configuration boundary and expanded gitignore matching; README
table formatting was also normalized by the owner. No post-commit runtime
verification of that document commit is claimed.

The next objective is BibTeX formatting. The owner already added a bibtex-tidy
entry to pkgs/pkgs/treefmt-wrapper/config.nix, using locked Nixpkgs's
bibtex-tidy 1.14.0 for *.bib and **/*.bib. Keep that choice and explicit
formatting options: two-space indentation, alignment 14, blank lines, in-place
write/no backup, and disabled sorting, curly/numeric conversion, Unicode escaping,
lowercasing, duplicate/empty-field removal, comment stripping and value wrapping.

Integration validation found and fixed two concrete problems:
- With nonterminal stdin, upstream v1.14.0 CLI's automatic stdin detection causes
  its argument parser to lose trailing filenames after options; treefmt then
  fails with '--modify/-m is only valid when specifying input files'. A small
  writeShellScriptBin launcher exports PRE_COMMIT=1 before exec, using upstream's
  existing switch to disable that detection for file-based callers. The scope
  is only the formatter process, not the user's environment.
- --blank-lines together with --no-tidy-comments adds an inter-entry blank line
  on every pass. The owner explicitly chose to retain blank lines and enable
  --tidy-comments, accepting normalization of whitespace around comments.

The owner authorized repeated 120s builds of tmp/bibtex-treefmt-check.nix and
full nix flake check --no-write-lock-file -L for this task only. The self-contained
temporary integration derivation invokes the independent wrapper with DEVNULL
stdin against root/nested fixtures. After fixes, fresh execution passed content
checks for comment text, entry/field case, key/field order, Unicode, duplicate and
empty fields, string concatenation and crossrefs, no backups and byte-exact
second-pass idempotence. This is fixture evidence, not a general proof of all
BibTeX/BibLaTeX semantics. Upstream v1.14.0 CLI/option/format source and the locked
Nixpkgs package declaration were inspected through the GitHub connector.

Full flake check passed on x86_64-linux; treefmt traversed 178 files, processed
174 with zero changes. Other incompatible systems were skipped; existing suites
may reuse cached results. git diff --check passed. No lockfile or project staging
changes were performed. Current implementation diff is the single treefmt
config.nix; temporary verification is in ignored tmp/, not a new repository test
framework. The owner has since staged config.nix; the agent did not stage it.
README/CHANGELOG do not yet describe BibTeX support. Keep current public boundary and deferred
canonical changelog-header synchronization intact.

The owner requires TeXmacs and org-texmacs acceptance and explicitly requested
static review first. They authorized locating org-texmacs under ~/Projects.
Read only its relevant local source/docs/tests, without editing that repository
or executing either application. Its default native citation worker delegates
.bib text to TeXmacs parse-bibtex-snippet; native input ownership preserves
duplicate fields/entries, while used keys must resolve uniquely. Its documented
CSL path has separate math limitations; native acceptance does not certify CSL.
Local packaging targets TeXmacs 2.1.5. Upstream TeXmacs parser/encoding source
was inspected on master, not an exact runtime-tested 2.1.5 snapshot.

Static findings: ordinary valid UTF-8 BibTeX is a plausible compatible target;
indentation/alignment/blank lines do not add a consumer-specific syntax obstacle.
No-sort and preserved keys, braces/quotes, case and Unicode avoid unnecessary
changes to native reader inputs. This is not a semantic-equivalence guarantee.
bibtex-tidy 1.14.0 always decodes/writes UTF-8; TeXmacs also accepts some legacy
western encodings, so non-UTF-8 sources can be damaged by formatting. Its
formatValue always unwraps input value newlines and normalizes page-range dashes;
--no-wrap only disables output wrapping. Invalid/extended BibLaTeX, math commands,
font coverage and duplicate used keys retain consumer-side limits. No parameter
change was made for that static review, and no tests/builds ran at that stage.
The later isolated native parse/bibliography experiment is described above;
full consumer export and PDF/render comparisons remain unperformed.

The owner narrowed acceptance to originally accepted UTF-8 .bib files remaining
accepted after formatting; exact semantic/native-tree/rendering equality is not
required. They prefer no TeXmacs/org-texmacs test dependency, but explicitly allow
TeXmacs as a fallback while excluding org-texmacs. Recommended design is a
TeXmacs-only independent passthru.tests.bibtex derivation: direct native parsing
plus plain/alpha/abbrv bibliography generation before and after formatting, fixed
expected keys/item counts to detect empty recovery, and existing idempotence checks.
No Emacs test driver, org-texmacs worker/code or cross-repository imports. This
exercises org-texmacs's shared native parser/style core, not its full export layer.
A no-TeXmacs test can validate formatting but cannot establish consumer acceptance.

Created only ignored tmp/bibtex-compatibility-draft.md and a companion .bib with
nine expected citation keys covering basic syntax, UTF-8, math, string macros,
preamble/comments, multiline values, duplicate/empty fields, crossref and verbatim
fields. These are a test specification and fixture, not an implemented or executed
suite. Proposed permanent paths are treefmt-wrapper/tests plus the existing suite
entry mechanism, with explicit dependency passing/check-name wiring. TeXmacs
headless invocation shape and native entry points were checked read-only against
consumer examples and upstream source; no new process execution/build occurred.

## Shared treefmt rules: owned by the committed wrapper package

Read-only review of the owner's committed treefmt refactor found a clean project
worktree. pkgs/pkgs/treefmt-wrapper/config.nix now owns enableDefaultExcludes,
settings and formatter programs previously in pkgs/modules/fp/treefmt/default.nix.
The moved rule values match the preceding module. package.nix calls
treefmt-nix-lib.mkWrapper with caller-provided imports and projectRootFile=null,
preserving existing passthru while adding passthru.imports. Its overlay supplies
config.nix. The subflake passes inputs.treefmt-nix.lib into the package aggregator
as treefmt-nix-lib through extraArgs; the treefmt group now includes the wrapper.
The legacy group discovers and exports it automatically.

The shared flake-parts module imports pkgs.treefmt-wrapper.passthru.imports,
then sets flakeFormatter=true, flakeCheck=lib.mkDefault true and projectRootFile
from moduleLocation. It reuses configuration modules, not the independently
evaluated package derivation: consumer overrides and root exclusions affect the
flake formatter, not the standalone wrapper. The standalone wrapper has no
projectRootFile marker or root-specific exclusions. Existing public-interface
and compatibility boundaries remain applicable, with the packaging role clarified
below.

The initial review did not run Nix evaluation, builds, formatting or tests; no
runtime success is claimed. The owner then authorized README/CHANGELOG updates
against HEAD and a commit draft based on both document diffs even if unstaged.
README now covers wrapper package/group membership, extracted rule ownership,
library/module passing and standalone-versus-flake configuration boundaries.
Both documents now include the earlier committed root/nested gitignore,
.gitignore and *.gitignore matching, which was still missing from their summaries.
Existing Org uppercase-property documentation already matches committed behavior.
CHANGELOG retains the public-interface scope and TODO 0.1.0. Its missing canonical
description header was
previously deferred by the owner and remains unchanged pending separate consent.

The documentation baseline remains committed HEAD; exclude any independent
config.nix edits. The complete document diff passes git diff --check.
No formatting, build or test ran for these edits.
The owner then clarified the intended packaging role: downstream users should
obtain the shared formatter in their package builds through mkFlake's default
treefmt overlay group. The agent initially suggested a new public overlay export
would be needed; that was wrong. Existing mkFlake already supplies the group to
downstream per-system pkgs, including pkgs.treefmt-wrapper. It is part of the
functionality intentionally carried by mkFlake, not a new standalone root-overlay
API or a broad promise for accessible package outputs. Compatibility remains
unpromised. Packages using that pkgs.callPackage can request treefmt-wrapper and
put it in nativeBuildInputs. No separate overlay import is necessary.

README now explains this path in its public mkFlake section and distinguishes
direct root package-output use from this intended packaging support. CHANGELOG
records the packaging formatter under lib.mkFlake / Treefmt integration.
Internal configuration ownership remains documented under repository maintenance.
tmp/commit.md now contains
`docs(treefmt): document mkFlake formatter support for package builds`, based only
on both document changes as explicitly requested. The final document diff passes
git diff --check. No formatting/build/test ran; no project staging occurred.
The owner committed this documentation, as recorded above. The former draft is
no longer pending. New BibTeX config changes belong to the subsequent task.

## text-fmt v1: committed and build-verified

The owner reviewed a minimal plain-text formatter plan, then authorized Haskell
implementation, continuing README/GAW maintenance and an implementation-before
checkpoint. That checkpoint used
`chore(memory): record adopted text-fmt rules and implementation scope`.

Adopted byte contract (supersedes the original blanket rejection of unpaired CR):
1. Reject NUL.
2. Replace original CRLF pairs with LF, preserving every other byte.
3. Append LF to a nonempty result if it lacks a final LF.
4. Reject if that candidate still contains CRLF, which would change on another pass.
Interior unpaired CR is retained. A terminal CR or an extra CR immediately before
an original CRLF is rejected. Candidate CRLF detection is equivalent to comparing
T(T(x)) with T(x), without producing a second output. Keep all other whitespace,
blank lines, BOM and non-UTF-8 bytes; no extra rules, encoding conversion, shared
formatter library or general fallback dispatch. Shared treefmt matches only
*.txt and **/*.txt.

Implementation under pkgs/pkgs/text-fmt/cabal has independent Format, File and
Cli modules. Strict ByteString conversion uses a Builder and candidate CRLF
validation. File/CLI follow gitignore-fmt: multi-file processing, --check,
maximum status 0/1/2, no rewrite on unchanged bytes, symlink/nonregular rejection,
same-directory temporary replacement, permission preservation and exception
cleanup. Atomic rename is the commit point; interruption after successful
replacement cannot promise rollback. No concurrency/transaction framework.

Package uses callCabal2nix, doCheck=true, doHaddock=false and mainProgram=text-fmt.
Native format/CLI tests live with the package; Haskell byte fixtures avoid raw
.txt fixtures being ignored or normalized by treefmt. Do not couple tests to
README/CHANGELOG inputs. tests/suites/text-fmt/test-overlay.nix selects the package
itself from prev. Root flake.nix, tests/default.nix args/mkChecks.args and expected
names are wired explicitly. Passing pkgs never implicitly injects its members.
Group membership in pkgs/pkgs/default.nix accompanies root test wiring because
root pkgs only applies treefmt and nix groups; legacy automatically exports it.
Independent mkChecks API acceptance remains intact.

Authorized validation on x86_64-linux: the formatted package freshly compiled
with GHC 9.10.3 and passed both native suites. Pure tests cover 55,987 short byte
sequences against an independent oracle, 255 individual non-NUL interior byte
values, goldens, unsupported inputs and idempotence. CLI tests cover filenames,
statuses, multiple files, metadata, symlink/directory/FIFO rejection, eight injected
IO failures and interrupted-write cleanup. Package and its check select the same
derivation, not two independent test executions. Full flake check passed;
treefmt traversed 174 files, processed 171 and changed none. Other systems were
skipped and unrelated checks may have reused cache. A byte/mode comparison of
all 174 files and complete file sets matched the validation snapshot. These tests
ran before project commits, not as post-commit reruns.

Validation used tmp/text-fmt-source to include then-untracked sources without
staging. This Nix's fmt forwards positional args, so invoke the snapshot with
`nix run --no-write-lock-file path:<snapshot>#formatter.x86_64-linux -- --walk filesystem`
from its root. Wrapper tree-root-file=flake.nix conflicts with extra tree-root;
Git walking sees ignored snapshot files as absent. Build/check use explicit
path:<snapshot> references. Formatting was synchronized only to scoped project
files. No lockfile change. The snapshot remains in ignored tmp/; source files
are now committed, so the earlier untracked-file limitation is resolved.

The owner requested three commits, each following request staging -> draft
message -> wait for owner commit -> next batch. Each batch was explicitly
authorized, staged with explicit paths, reviewed in full and passed staged
whitespace checks. The owner committed:
- Package/native tests and root check/group wiring (15 files, 508 added lines) as
  `feat(pkgs/pkgs/text-fmt): add a Haskell plain text formatter`.
- Shared treefmt .txt registration only (8 added lines) as
  `feat(treefmt): normalize plain text files with text-fmt`.
- README and CHANGELOG as
  `docs: document plain text formatting and native tests`.
After each commit, all 174 committed blobs/modes exactly matched its reviewed
index. No project commits were executed by the agent. Project worktree is clean.

Before document staging, read readme/changelog skill workflows and complete
documents; audited changes since the last README commit against the now-committed
package and module. README covers byte rules, CLI/safety, package export, group,
check wiring, native tests and package/check build examples (same derivation).
CHANGELOG records the shared .txt behavior under lib.mkFlake, leaving internal
implementation detail in README. Preserve public-interface boundaries and Org
TODO 0.1.0 state/time; no release, freeze or publication is claimed. Scoped snapshot
formatting processed both final documents without changes and matched their
staged bytes. No full flake check was rerun for that final document-only revision.
The original pending CHANGELOG request was replaced by the implemented entry.

This implementation and three-commit delivery are complete. Await the next
objective; no further staging or tests are pending. Final source inspection and
commit verification do not establish fresh post-commit runtime validation.

## gitignore-fmt Haskell rewrite: committed and build-verified

The owner committed the package-test migration and Haskell source whitelist,
then explicitly authorized the Haskell rewrite. This supersedes the migration
phase's earlier restriction below. Keep Cabal sources inside
pkgs/pkgs/gitignore-fmt/cabal, with separate pure formatting, file operations,
CLI modules and native format/CLI suites. Preserve the whitelist convention,
byte handling, comment barriers, duplicates, CLI statuses and file safety.
The former shell script and package-local Python test wrapper/runner are removed;
26 golden and 10 invalid fixtures are retained in native tests, with permutation,
arbitrary-byte, multi-file, metadata, IO-failure and interruption coverage.

The owner suggested removing unnecessary let/in from package.nix. It now returns
haskell.lib.overrideCabal (haskellPackages.callCabal2nix ... ) directly, with
doCheck=true, doHaddock=false and mainProgram set. No recursive package binding
or passthru alias is needed: tests/suites/gitignore-fmt/test-overlay.nix selects
prev.gitignore-fmt itself, whose check phase executes Cabal tests. Other packages
retain their independent passthru.tests.regressions. Independent mkChecks
assembly tests and tests/default.nix are unchanged.

An initial build found overrideCabal cannot accept meta as a generic-builder
argument; mainProgram is a direct override field. A later build found Setup
test does not put the package's executable on PATH despite build-tool-depends;
the CLI test locates the sibling built executable from its own executable path,
falling back to the Cabal-provided PATH. Both issues are fixed. The final
authorized direct-package Nix build compiled with GHC 9.10.3 and passed both
native suites on x86_64-linux, including eight injected IO failures and an
asynchronous-interruption cleanup test. git diff --check passed before README
maintenance. These were actual fresh test executions, not cache reuse.

README maintenance was deferred until this rewrite and is now committed: Haskell
implementation, package-owned tests, Org formatter inventory and current root
formatting coverage. Preserve the pre-existing CHANGELOG edit.
The owner staged the 14 implementation/test paths and ran nix fmt themselves;
At validation time README and CHANGELOG were unstaged, with README explicitly
planned as a separate commit. No project staging was performed by the agent. Both staged and unstaged
diff --check pass; implementation worktree matches its index. The owner then
authorized testing/building. A fresh direct-package build of the formatted source
compiled and passed both native suites. The full nix flake check
--no-write-lock-file -L passed on x86_64-linux, including treefmt and the unchanged
assembly entry. Other incompatible systems were skipped by default. Existing
checks may use cached derivations; only the direct-package suites are claimed as
fresh executions. No lockfile changes or project mutations were performed by
the agent during validation.

Reviewed the complete staged diff: implementation, packaging, tests and suite
wiring form one coupled refactor; no split needed. Prepared tmp/commit.md with
`refactor(pkgs/pkgs/gitignore-fmt): rewrite the formatter in Haskell` and Chinese
bullets for Cabal modules, native tests and the direct package check. The owner
committed it under that title. Polling detected HEAD movement, and read-only
verification compared all committed package/suite blobs and modes to the reviewed
index: all match, including deletion of the three former shell/test files.
Tests ran before commit; no post-commit rerun is claimed. No project staging or
history mutation was performed by the agent.

Implementation and README synchronization are complete. After the implementation
checkpoint, the owner separately staged README. Reviewed its entire staged diff
and prepared `docs(readme): document native formatter tests and Org integration`.
The owner committed that README-only change under the prepared title; read-only
verification confirms its 33 additions/19 deletions and exact reviewed README
blob/mode. The commit immediately follows the Haskell rewrite commit. README
covers this rewrite, the earlier package-test migration and current Org formatter
wiring; no additional checks were needed for committing that already-validated
content. No ordinary Git writes were performed by the agent. Preserve unrelated
changes outside this completed scope. Tests remain self-contained without document
inputs. No project-parent association is claimed for dirty-worktree validation.

## Package-owned test migration: committed and build-verified

After evaluating Haskell/Perl for gitignore-fmt, the owner expressed a Haskell
preference and authorized read-only review of their existing Haskell GAW project.
That reference project keeps Cabal sources/native tests together, separates pure
rules from IO adapters and includes Cabal suites in the package check phase.
At that earlier phase, the owner selected only test migration. The later Haskell
rewrite above supersedes that phase restriction for gitignore-fmt; the other
packages retain independent test derivations, not mandatory package check phases.

Moved eight files byte-for-byte from tests/suites/{gitignore-fmt,org-fmt,
nix-flake-patched}/ into each corresponding pkgs/pkgs/<name>/tests/ directory.
They include check wrappers, runners, org semantic helper and patched-Nix fixtures.
Compared every moved file to its original HEAD blob after migration: all eight
match exactly. Do not change their assertions, error cases or expected output as
part of the move. Suite test-overlay.nix entries remain at their existing paths,
now selecting prev.<package>.tests.regressions; check names and tests/default.nix
are unchanged. Independent mkChecks acceptance, library/package aggregation suites
and ordinary test discovery remain intact.

Each package exposes passthru.tests.regressions via its local test wrapper.
Formatter tests depend on argument-overridable normal and fault-injected packages;
their passthru passes callPackage ./package.nix args so the override interface and
current package arguments are preserved. Passing the internal writeShellApplication
result alone would lose the callPackage-level override interface. Patched Nix
keeps baseNix/patches metadata, original overriding methods and existing upstream
tests, adding the independent regressions test through its metadata extension.
No test is put in the package's own build dependency chain, avoiding a self-cycle.

The owner authorized scoped formatting and a three-package test build through
the existing tests/default.nix entry. The first validation command incorrectly
called nix-flake-patched with the default Nix (2.34.9), triggering its unchanged
2.35.3 assertion. Read the original overlay: it explicitly supplies nix_2_35.
After explaining and obtaining authorization for the corrected exact command,
the three tests built successfully on x86_64-linux using that original selection.
The build reused cached results; no fresh test-process executions are claimed.
Formatting and git diff --check passed. No full flake check was run; at validation
time the new directories were untracked, so the command imported package definitions
from the working directory. The migration changes only the three package
definitions and suite entry files, plus the eight moves.

The owner explicitly authorized staging the 22 new/old migration paths only.
Staged diff shows eight R100 moves and six package/suite wiring edits, with no
test-content changes. The pre-existing CHANGELOG edit was excluded; README was
not edited or staged. The staged diff is suitable as one commit and passes
diff --check. Prepared tmp/commit.md with title
`refactor(pkgs): colocate package regression tests`, describing the moves and
passthru-backed suite entries. The owner committed it as
`refactor(pkgs): colocate package regression tests`. Read-only verification found
the expected eight R100 moves and six wiring edits; committed modes and blobs
match the reviewed implementation. Validation was before commit, not after.
No project history mutation was performed by the agent.

The test migration phase is complete. The separately authorized Haskell rewrite
is described above. Keep tests self-contained; do not restore README/CHANGELOG
test inputs. README maintenance was deferred from migration to that rewrite.

## org-fmt v1: committed and targeted regression suite verified

Current test-design constraint (owner correction): the owner rejected feeding
README/CHANGELOG paths from root flake into org-fmt tests. The entire
org-fmt-documents/documents argument chain and generated JSON document list were
removed; suite fixtures must be self-contained. Do not recreate this coupling through
ancestor-path reads or a differently named input. Normal root treefmt document
formatting is separate and remains enabled. Earlier real-document test evidence
below describes the superseded design, not an ongoing suite requirement.
Five project files now remove that wiring and the two document cases, leaving
30 self-contained cases. Scoped formatting and diff --check passed. The targeted
build through tests/default.nix passed 30/30 on x86_64-linux, with 48 Emacs
processes and 9.401s suite time. No full flake check was run for this correction.
The owner staged and committed all five corrections as
`test(org-fmt): remove repository document dependencies`. The committed blobs and
modes exactly match the reviewed/tested files. Validation ran before commit, not
after. No project staging or commit was performed by the agent. This correction
is complete; the self-contained fixture requirement remains a design constraint.

The owner adopted the v1 design below, then authorized fixing review findings and
constructing complex regression fixtures. They separately authorized repeated
scoped formatting, a targeted build and a build through tests/default.nix with
README/CHANGELOG copies. Targeted implementation checks were followed by a
separately authorized full flake check, described below.
CHANGELOG under Added / lib.mkFlake now describes the implemented shared Org
formatting, not a standalone public package or a published release. README feature
synchronization remains future work. This is completed pre-0.1.0 implementation;
passing tests and its commit do not freeze scope or finalize a release. Org-TeXmacs
is an unknown special-block regression sample, never a dedicated adapter or
promised integration.

Adopted design and limits:
- Use full org-element-parse-buffer -> AST transformation ->
  org-element-interpret-data, not AST-directed source edits or text replacement.
  Reuse native Org parsing/serialization rather than reimplementing formatting.
  The owner reports exploratory interactive Emacs results were broadly acceptable
  for ordinary documents, complex headlines, planning, properties and source
  blocks. This is owner-reported evidence, not an executed acceptance suite.
- Accept native serialization normalization rather than byte preservation, subject
  to actual semantic, idempotence and real-document tests. Reconsider the full
  round-trip only for demonstrated unacceptable semantic changes, not theoretical
  fidelity concerns.
- Set headline :pre-blank and :post-blank to 0. At the start of its section, set
  :post-blank to 0 for the consecutive planning/property-drawer/drawer prefix,
  determined by AST order even if source blanks separate them. This is spacing
  grouping only; ordinary drawers retain their actual Org syntactic ownership.
  Do not remove blank lines owned by other body elements.
- Leave paragraphs, body drawers, items/lists, footnotes and all blocks to the
  native serializer. No universal post-blank mapping or extra blank-line rules.
  Native source-block indentation/escaping is acceptable; do not invoke embedded
  language major modes, indent-region or external language formatters.
- No third-party Org formatter, org-tools/ox-org dependency, special-block plugin
  system, separate Emacs package framework or extra org-table-align pass without
  a demonstrated test need. Avoid new generic configuration/abstraction frameworks.
- Use existing package/overlay discovery in pkgs/pkgs/org-fmt/{package.nix,
  overlay.nix,org-fmt.el}; include it in treefmt group and existing export group.
  Register .org in shared pkgs/modules/fp/treefmt/default.nix, with no new flake.
  Emacs batch -Q must avoid interactive user configuration. Fix
  org-src-content-indentation=2, org-tags-column=77, org-odd-levels-only=nil;
  Emacs/Org versions come from the locked Nix dependency.
- CLI org-fmt FILE... and org-fmt --check FILE...; status 0 success/unchanged,
  1 check-needs-formatting, 2 argument/file/runtime error. Write only on change,
  use same-directory temporary replacement, preserve normal permission bits,
  clean up temporary files, retain originals on failure, do not silently hide
  errors or follow symbolic links for modification. Keep file handling simple.

Committed implementation and verification:
- Package, overlay, shared registration, treefmt-group membership, .el whitelist
  and root/test wiring exist. The owner corrected the launcher to use
  lib.getExe' emacs-nox "emacs". writeShellApplication/emacs-nox/batch -Q is suitable;
  the redundant runtimeInputs was removed by the owner. No separate flake,
  compilation stage or Emacs package framework was introduced.
- After the initial deliberate Org exclusion, the owner formatted and committed
  README/CHANGELOG as `style(docs): normalize Org formatting in README and CHANGELOG`,
  then committed root activation as `feat(treefmt): include Org files in formatting
  checks`. Root no longer excludes *.org. The activation commit changes only that
  exclusion and matches the reviewed staged blob/mode. Real-document suite tests
  still use copies in the isolated build, in addition to root formatting checks.
- Tests exposed a real CLI defect: an existing file named --unknown was formatted
  when passed as an option. The script now rejects unknown leading flags with
  status 2 and requires -- for leading-dash filenames. Native AST transformation
  and atomic writeback were retained; no production fault switches were added.
- Replaced the small smoke check with runner.nix (Python), semantics.nix (Elisp
  projection), and a test-only fault-injected Emacs wrapper in check.nix. All stay
  in tests/suites/org-fmt and existing mkChecks. Independent mkChecks acceptance
  remains intact. Scope arguments supply document paths; no ancestor imports.
- Semantic projections exclude positions, blanks and incidental text properties,
  but compare containment, headline fields, timestamps, node properties, lists,
  counters/tags, paragraph text, table/formula data, affiliations and actual Babel
  code/language/switches/parameters. Babel's light reader does not execute code.
  Native bullet spelling normalization for the same explicit counter is accepted.
  These projections test selected invariants, not all possible Org semantics.
- Four byte goldens and complex fixtures cover adjacent/empty/nested headlines,
  planning/properties, leading/body drawers, paragraphs, nested lists/footnotes,
  tables/affiliations, multiple source languages, -i/:preserve-indent, escaped Org
  source, export/example/unknown special blocks and Unicode/CRLF/empty/missing-LF.
  Each valid fixture compares semantics, strict second-pass bytes and unchanged
  metadata, plus exact --check status/no-write behavior. User-init isolation,
  help/no-argument/flag handling, spaced/Unicode/dash filenames, multi-file error
  aggregation, permissions, missing/nonregular files and symlinks are covered.
- Five injected failures cover serialization, nearby-temp creation, partial write,
  mode setting and rename. Assert original bytes/mode/mtime/inode remain intact,
  temporary files are removed, and check mode avoids writeback. Unfaulted execution
  of the instrumented wrapper is also tested. These are build-local test effects.
- First run passed 22/29. Besides the CLI bug, harness failures came from Emacs
  --script action ordering (preceding --load became a formatter filename) and
  comparing native counter bullet spelling. Use ordered --load actions for fault
  advice and normalize that spelling while retaining parsed counters/containment.
  The repaired 29-case suite passed; then user-config and real-document coverage
  expanded it to 32. The build through tests/default.nix passed all 32 cases on
  x86_64-linux, including README/CHANGELOG copies. After CHANGELOG synchronization,
  the same authorized build was rerun and again passed 32/32 on final documents.
- The original implementation passed org-fmt-documents from root through the test
  scope. The owner subsequently prohibited that design; the correction above
  removes the path. Earlier targeted checks did not build the other suites or
  establish a full flake check.

The owner staged the complete 13-file implementation, removed redundant
runtimeInputs, and requested the Elisp Commentary/Code header. They then requested
a test rerun, commit message, waiting for HEAD movement, and GAW maintenance.
The rerun through tests/default.nix passed 32/32 on x86_64-linux with those final
changes and actual README/CHANGELOG copies. The owner committed it as
`feat(treefmt): format Org files with native Emacs serialization`. All 13 committed
blobs and modes exactly match the reviewed/tested index, including the new runner
and semantic helper. No project staging or commit was performed by the agent.
Tests ran before commit, not after. Earlier validation imported worktree paths
while the new helpers were untracked; they are now present in the committed tree.
The owner explicitly limited commit maintenance to HEAD; do not incorporate or
report changes outside that committed baseline in these handoffs.

Subsequent full verification and next objective:
- Ran the authorized `timeout 120s nix flake check --no-write-lock-file -L` once.
  It exited 0 with all checks passed; org-fmt rebuilt and reported 32/32. Other
  current-system check derivations were evaluated and already satisfied/cached.
  It omitted incompatible systems; do not claim all-platform verification. This
  check ran before the root activation commit against its reviewed implementation,
  not as a post-commit rerun. No lockfile update occurred.
- The owner noticed the quiet delay at org-fmt. Before optimization the runner
  started Emacs for every CLI assertion and semantic comparison, and printed only
  failures and the final summary. The instrumentation-only baseline below measured
  the repeated startup cost; the optimized runner now reports normal progress.
- Owner sequence: commit current activation, wait for HEAD, update GAW, then
  prepare test optimization. The commit/wait/maintenance phase is complete.
  Prepare a concrete approach to measuring durations and reducing repeated Emacs
  startup while preserving packaged CLI, failure-injection and independent
  mkChecks acceptance coverage. The owner then requested modifying the tests.
  Scoped formatting and repeated targeted builds were separately authorized for
  this task. Instrumented original execution passed 32/32, measuring 158 Emacs
  subprocesses and 33.688s inside the suite.
- Optimization is committed in only tests/suites/org-fmt/runner.nix and
  semantics.nix. Ordinary valid fixtures share five processes:
  packaged CLI formatting, semantic comparisons, reverse-order idempotence,
  formatted check and original-input check. Every fixture retains goldens where
  specified, semantic comparison, byte/mode/mtime/inode snapshots, no-write checks
  and temp cleanup. Original-input check verifies each filename's diagnostic count
  as well as the aggregate exit status. CLI, config isolation and failure cases
  still use separate processes. No production, package, discovery or mkChecks
  acceptance change was made.
- The semantic helper accepts multiple original/formatted pairs, returns keyed
  JSON true/error results and continues after individual mismatches/errors. The
  runner verifies complete result keys and each actual result. A deliberately
  changed headline precedes real pairs as a negative control: it must report a
  mismatch without hiding later successful comparisons.
- Progress now prints START/END phase durations, independent case START/PASS times,
  named fixture outcomes, total suite seconds and Emacs process count. Timings are
  logs only, not nondeterministic derivation results or pass thresholds. The named
  result JSON contract is unchanged.
- First optimized run passed 32/32 with 48 Emacs processes in 9.523s. After adding
  the negative control, final build through tests/default.nix again passed 32/32,
  using 48 processes in 9.504s. Relative to the instrumented baseline this is about
  72% less elapsed suite time (one local measurement per version, not a statistical
  benchmark; excludes Nix evaluation/build setup). Scoped nix fmt and diff --check
  passed. No full flake check was rerun for this test-only optimization. The owner
  staged both files and committed `perf(tests/org-fmt): batch formatter and semantic
  checks`. The committed blobs and modes match the reviewed/tested implementation.
  Validation ran before commit, not after. No project staging or commit was
  performed by the agent. The optimization/commit phase is complete.
- README synchronization and remaining 0.1.0 release work remain pending. The last
  README describes the former root exclusion and lacks Org formatter/suite details.
Keep the narrow v1 scope; expand only for real test defects, not speculative
complete Org coverage. Overall 0.1.0 scope remains unfrozen.

## Intended public interface and compatibility boundary

The owner explicitly limits the intended interface for other projects to the
root flake's lib output and functionality supplied through its functions,
including mkFlake's development shell and treefmt integration. This is a scope
decision, not a compatibility promise: compatibility is not currently promised
even for this intended public interface. Do not describe public availability
as a stable API or infer a compatibility policy from the planned 0.1.0 release.

Other externally accessible contents are not intended as direct public interfaces
and carry no compatibility guarantee. This includes individual packages, package
outputs, internal overlays, the local subflake, source-level imports and repository
checks. Distinguish the public lib.packages helpers from package outputs. Technical
accessibility and README implementation details do not broaden this boundary.
Earlier references to public helpers describe intended exposure, not stability.

The owner requested applying this boundary to both README and CHANGELOG. README
now puts intended public functions and mkFlake functionality first, followed by
a dedicated repository-internals/maintenance section containing subflake layout,
direct imports, packages and repository tests. It also synchronizes the committed
input ownership, Org exclusions, gitignore formatting coverage, internal formatter
behavior and suite wiring. CHANGELOG now summarizes public helpers and inherited
treefmt/development-shell behavior; standalone package inventories, test counts
and repository-only ignore fixes were removed from the release summary. Formatter
failure safety and patched-Nix behavior remain through their mkFlake effects.
The owner adopted an initial-release presentation: 0.1.0 has only Added entries,
describing available capabilities rather than development fixes relative to an
unreleased predecessor. mkFlake validation and gitignore failure safety/root and
nested matching are folded into their corresponding capability descriptions.
Under Added, the owner chose level-three headings named lib.mkFlake,
lib.mergeAttrsRecursive, lib.packages and lib.tests. Group treefmt and the Nix
development shell under mkFlake, and overlay/module helpers under packages;
use paragraphs or lists within these interface headings as needed.
Both documents explicitly withhold compatibility promises. The TODO 0.1.0 state,
version and release status are unchanged; NEXT/DONE transitions remain human-only.
The owner staged and committed both documents as
`docs: clarify public interface and organize initial release notes`. The committed
blobs and modes match the fully reviewed staged diff; the project worktree is clean.
Implementation evidence was committed source; existing README boundary edits were
preserved. Reviewed the complete resulting diff and git diff --cached --check
passed. No project staging, formatting, build or test was performed by the agent
for this documentation change. Next work depends on the owner's scope/freeze
decisions; do not infer release readiness from this documentation commit.

## Initial 0.1.0 changelog: development draft created, not frozen

The owner plans 0.1.0 but explicitly says scope/TODOs are not frozen. They asked
for CHANGELOG.org maintenance under the supplied git-maintenance changelog skill
and a deeper review of commit history. No prior changelog or local release tags
were found. Read bounded history from the initial commit through the current
changelog-whitelist commit, including bodies and selected historical library API
trees, and verified the resulting public source. Created only CHANGELOG.org,
using the adopted Org lifecycle metadata and a new TODO 0.1.0 entry, with Fixed
and Added summaries. No NEXT/DONE, CLOSED, early CUSTOM_ID, release date, tag or
publication claim. No detailed CHANGELOGS file yet; scope/version identity and
complete detailed notes remain prerequisites for later human freeze/release work.

The initial draft covered the final shared library/constructor/group/mkChecks contracts,
mkFlake argument function and per-system packages, treefmt/language support,
formatter packages and patched-Nix outputs, independent checks and key fixes
(diagnostics, safe formatter failures/writeback, root matcher and .gitmodules).
Superseded development-only APIs were not mislabeled as upgrades from a released
version. Baseline is committed source; no staged/worktree implementation change
was used. Recent .gitignore commits corrected .gitmodules and explicitly admit
CHANGELOG.org plus CHANGELOGS/*.org. Read-only check-ignore --no-index matches the
root file's negation rule. The draft was subsequently committed as
`docs(changelog): initialize the 0.1.0 development entry`. No project staging,
build, formatter, test, README or configuration edit was performed.

Remaining scope: owner review/freeze decisions, later detailed release manuscript
and release verification. The owner resolved the Org coverage issue in
`chore(treefmt): exclude all Org files from formatting checks`; at that point root
treefmt.settings.excludes contained *.org, *.patch, LICENSE and flake.lock. The
later root Org activation described above supersedes that exclusion.
This configuration was inspected, not executed in this documentation task.
The subsequent authorized README/CHANGELOG organization described above replaces
the broad draft inventory with a public-interface summary and moves implementation
details into README. That documentation synchronization is now committed.

## gitignore-fmt: hardening, root matching and activation committed

The owner committed the whitelist-style formatter package, treefmt integration
and formatted root .gitignore. At review HEAD is
`style(git): format .gitignore with pkgs.gitignore-fmt`; project was clean at start.
The owner initially requested review/test design, including errors, idempotence
and simplification, then authorized optimizing the script and adding tests, with
further fixes driven by test failures. Execution/format/build commands still
require separate authorization. Inspected the complete 181-line script and
current suite wiring.

Static findings: format_file is invoked in an if condition, so its commands cannot
rely on set -e for failure propagation (confirmed in the GNU Bash set manual).
mkdir, sort, reads and writes need explicit failure handling. In particular a
failed sort can feed empty data into rendering; a failed cat write can be masked
by the following successful printf. cmp's different/error statuses are conflated
by if ! cmp. Final cat > file truncates before writing and is not a safe commit
boundary. These are static code-path findings, not executed reproductions.

Implemented test contract: byte-exact golden fixtures, exit/status/diagnostic and
unchanged-input assertions; format twice equals once, then --check succeeds
without writes for every valid fixture. Check mode returns 0 for formatted,
1 for needs-formatting, 2 for invalid input/operational failure.
Cover headers/sections, anchors, root/directory/glob grouping, stable sorting
within detached-comment barriers, attached/EOF comments, CRLF/empty/missing-LF,
escaped !/#/spaces and duplicate retention. Add CLI paths, mixed multi-file
statuses, injected sort/cmp/write failures, cleanup and per-file non-destructive
failure tests. Avoid comparing general Git semantics across intentional root
anchoring/header insertion; semantic checks belong to already-conforming inputs.

Recommend retaining --check for standalone CI and read-only verification; current
treefmt integration uses normal mode. Prefer explicit error propagation and safe
writeback before performance rewrites. Tests should run the packaged command via
a small isolated suite using Python byte fixtures, injected arguments and the
existing lib.tests path; no parent-directory imports or self-discovered test
acceptance changes.
Implementation written: explicit error propagation, separate rendering,
same-directory temporary replacement preserving mode, explicit symlink rejection,
and isolated package-level tests including command-failure injection. Wire the
package through the root/test args as with nix-flake-patched, preserving independent
mkChecks acceptance. Added a runner with 51 named cases (golden bytes, all-valid
idempotence/check invariants, invalid inputs, paths/permissions/symlinks, mixed
multi-file modes and nine command-failure injections). The owner authorized
repeated scoped formatting and a targeted Nix build of the suite from worktree
paths, since the new tests were initially untracked and omitted from Git flake sources.
The first run passed 47/51: the mock cmp incorrectly assumed coreutils contains
cmp, which also exposed the package's missing explicit diffutils dependency.
Added diffutils to runtimeInputs and fixed the shim; the next build passed all
51 cases. Subsequently strengthened fault tests to verify check mode never
reaches writeback commands. The owner approved final package.nix formatting and
a build through tests/default.nix; both passed, including all 51 strengthened
tests through the real assembly/name guard. Normal package and fault-injection
package builds passed writeShellApplication's checks. Validation is x86_64-linux
only and does not run the heavy nix-flake-patched regression or full flake check.

CLI now accepts -- before file names and rejects unknown leading flags, NUL
bytes and symlinks explicitly. Normalization/order/comment rules are otherwise
retained. Invalid/failed files are unchanged; multi-file processing continues and
aggregates errors. Same-directory replacement preserves mode; already formatted
files and --check preserve bytes, mode, mtime and inode. No claim of a lock or
concurrent-writer exclusion is made. Final scoped formatting and diff --check
passed. The owner staged and committed all seven files as
`fix(pkgs/pkgs/gitignore-fmt): handle failures safely and add regression coverage`.
Every committed file blob and mode matches the reviewed staged implementation,
including the runner and root/test wiring. Tests ran before commit, not after.

The owner requested commit drafting, waiting for HEAD movement, then waiting for
their root excludes edit/staging and a second draft/commit before updating GAW.
After the first commit, the owner paused to correct formatter includes separately:
`fix(treefmt): explicitly match root gitignore files` adds literal .gitignore
alongside **/.gitignore. That committed diff was inspected. The owner then
committed `feat(treefmt): include the root gitignore in formatting checks`, removing
.gitignore from the root treefmt.settings.excludes list. Its full diff matches the
reviewed staged deletion. No staged or unstaged project files remain. This
checkpoint associates the inspected final activation snapshot, retaining the
reviewed hardening and matching correction. No README or lockfile change was
made. README still describes .gitignore as excluded and lacks this new tool/suite.

No treefmt pattern-matching test, formatter execution or full flake check was run
after the matching/exclusion edits. The owner described includes as seemingly
fixed; this is not runtime evidence. The 51 passing script regressions validate
the tool, not the final treefmt integration. Await the next instruction.

## mkFlake argument diagnostics: committed

The owner reported an unreadable list-comparison assertion for a missing
moduleLocation. pkgs/flake.nix now computes missingArgs and uses nixpkgs.lib.assertMsg
for the existing return-attrset, required-attributes and specialArgs-attrset checks.
Missing-field errors identify mkFlake, list the absent attributes and suggest
moduleLocation = ./flake.nix; or __curPos.file in the argument function's result.
The original validation conditions and argument semantics are unchanged, with
the additional function-type guard described below. Only pkgs/flake.nix was
modified. The owner authorized scoped nix fmt and a
30s impure nix eval deliberately omitting moduleLocation. Formatting and diff
--check passed. Eval initially could not access the daemon in the sandbox; the
same authorized command succeeded in reaching the intended failure after
escalation, emitting the new explicit message. Exit 1 is expected for that probe;
no full flake check or builds were run.
Follow-up: the owner requires diagnostic names to use mkFlake at most, never
lib.mkFlake. All four messages now use that prefix. Added a leading isFunction
assertion for argsFun before args is forced, with an argument-function example.
This prevents the generic non-function call error for a second argument attrset.
The owner separately authorized formatting and a 30s eval passing {} as that
argument. Formatting changed no files; the probe reached the expected explicit
mkFlake error (exit 1).
The owner requested commit drafting, waiting for HEAD movement, then GAW update.
Drafted `fix(lib.mkFlake): clarify invalid argument errors` from the staged diff.
Polling observed HEAD move from the locked-Nixpkgs update to that diagnostics
commit; its complete committed diff matches the reviewed staged change. Project
worktree is clean. This checkpoint associates the inspected diagnostics snapshot.
The two negative probes ran before commit; no full check, build or post-commit
rerun was performed. Await the next instruction.

## nix-flake-patched: upstream release-flake baseline

The patched Nix package is a temporary workaround for two upstream
nested-relative-flake-input bugs: #4811 (false circular imports) and #14762
(wrong source tree when reusing locked inputs). Its base derivation now comes
from a pinned upstream Nix release flake instead of the caller's Nixpkgs.

### Motivation

The previous base was selected from the caller's Nixpkgs (`nixVersions.nix_2_35`),
so updating a consumer's Nixpkgs could change the patched Nix build environment
even when the Nix source version stayed the same. The adopted goal is a stable
patched Nix build baseline across ordinary consumer Nixpkgs updates, with an
explicit, deliberate upgrade procedure.

### Dependency model

The local package subflake (`pkgs/flake.nix`) declares a version-specific
upstream Nix release input:

```nix
nix-2_35_6 = {
  url = "git+https://github.com/NixOS/nix.git?ref=refs/tags/2.35.6&shallow=1";
};
```

The upstream release is Nix 2.35.6, currently locked to commit
`4c9c2490ff10c6fc30f9675273af989569cf37da`.

The release's own Nixpkgs input remains independent of the repository's general
Nixpkgs input. It is currently the NixOS 26.05 release tarball locked to
`6f06d204d8f2d8761d9da78778745974a3216381`. The general Nixpkgs input is
maintained separately and currently follows nixpkgs-unstable at
`2074cc672349f14240fb7ea90d509e0b643e9dd4`. Preserve the distinction between
these dependency roles; do not make the upstream Nix flake's Nixpkgs input follow
the caller's Nixpkgs.

### Dependency injection boundary

The package framework receives a system-to-derivation mapping, not the entire
upstream Nix flake:

```nix
nix-2_35_6 = builtins.mapAttrs
  (_: packages: packages.nix)
  inputs.nix-2_35_6.packages;
```

The mapping is forwarded through `pkgs/pkgs/default.nix` and
`mkOverlays.extraArgs`. The overlay selects the host system's derivation:

```nix
{ extraArgs }: final_: prev_: {
  nix-flake-patched = final_.callPackage ./package.nix {
    nix = extraArgs.nix-2_35_6.${final_.stdenv.hostPlatform.system};
  };
}
```

Rationale: interpret external flake outputs at the flake boundary; pass only the
required values into the package framework; preserve an explicit per-system
mapping; avoid accessing the upstream Nix flake's internal inputs from package
overlays; continue using the caller's `callPackage` for the wrapper's ordinary
arguments.

The upstream Nix derivation supplies its own `appendPatches`, which retains its
underlying package scope and build environment. The wrapper's `fetchpatch`, `lib`
and test-construction dependencies still come from the caller's package set; do
not claim that every dependency of the wrapper or its regression-check derivation
is independent of the caller.

### Superseded alternatives

No longer current: selecting Nix from the caller's `nixVersions.nix_2_35`;
pinning a separate Nixpkgs revision solely to obtain the desired Nix version;
passing the complete upstream Nix flake through `extraArgs`; and accessing
`nix-2_35_6.inputs.nixpkgs.legacyPackages` to obtain a separate `callPackage`.
The selected release flake directly identifies the intended Nix source version
and supplies its own locked build environment and packaging implementation.

### Patches and maintenance rules

Both patches remain necessary for the selected Nix 2.35.6 baseline.

- #4811 false circular import detection: local patch
  `pkgs/pkgs/nix-flake-patched/patches/fix-circular-import.patch`. Identical
  relative flake-reference expressions can resolve to different source paths, so
  comparing unresolved relative references alone can mislabel nested inputs as
  circular. The local fix distinguishes resolved source paths while retaining
  detection of real active-path cycles.
- #14762 incorrect locked-source reuse: fetched from upstream commit
  `3337ecd3b0ce0dea6200364ccb2afd82f43a692f` (PR #15982), fixed-output and
  filtered to `src/libflake/flake.cc` via `fetchpatch`. Do not describe this as
  already merged upstream unless a new inspection establishes that status.

Upgrade procedure when intentionally upgrading the pinned Nix release: (1) select
the new upstream release; (2) update the version-specific input and its
references; (3) preserve the release's independent build dependencies; (4) recheck
both patches against the selected source; (5) update the exact base-version
assertion in the regression check; (6) run the regression suite; (7) remove each
patch separately once its fix is included upstream; (8) update repository
documentation and this memory. Ordinary Nixpkgs updates must not implicitly
upgrade the patched Nix baseline. Preserve the package interfaces `baseNix`,
`patches`, and `tests.regressions`.

### Verification

The regression suite constructs four variants (unmodified base, circular-only,
nested-only, combined) and now asserts `base.version == "2.35.6"`. The owner
reported that tests passed after migrating to the upstream release flake. The
final project source and lock graph were inspected, confirming the dependency
separation and the system-to-derivation mapping.

Keep distinct: user-reported test success, source/lock inspection, and anything
not actually performed. Do not infer from the latest lock-only commit that every
check was rerun against that exact commit, and do not record cross-Nixpkgs
derivation identity as an established result unless that comparison was actually
performed. A useful additional verification, if not already recorded, is to
compare the patched package's `drvPath` and `outPath` under two distinct general
Nixpkgs revisions while retaining the same pinned upstream Nix release. Occasional
non-blocking warnings were observed during validation; their precise causes and
disposition are not established, so do not invent a warning diagnosis or claim
every warning is resolved.

### Deferred platform-support issue

The root flake and local package subflake still declare
`systems = inputs.nixpkgs.lib.systems.flakeExposed`, chosen for convenience
rather than after a systematic assessment. The pinned upstream Nix 2.35.6 flake
provides native package outputs for x86_64-linux, aarch64-linux, i686-linux,
x86_64-darwin and aarch64-darwin; `flakeExposed` is broader, and the mismatch
causes an actual evaluation problem (user-confirmed). This is known and
intentionally deferred, not part of the completed migration. Keep distinct: the
systems this repository exposes, the systems selected by `lib.mkFlake` consumers,
and the actual platform support of shared packages and development tools.
Restricting the repository's own outputs to x86_64-linux was proposed but has not
been adopted.

## nix-flake-patched: implementation and README committed

Superseded below: this section records the original 2.35.3 acceptance history and
the earlier pinned-Nixpkgs base selection. The current baseline is the upstream
Nix 2.35.6 release flake described above; the version-specific and pinned-Nixpkgs
statements below are superseded.

Completed follow-up: the owner rejected the default-package/legacy-export equality
assertion and redundant defaultNix argument, changed flake.nix to pass
nix-flake-patched = pkgs.nix-flake-patched directly, and requested only tests/
adaptation. Updated tests/default.nix and the package suite check.nix to accept
that derivation directly, obtain baseNix/patches from it, and remove both the
legacy-export equality and defaultNix comparison. Retained base version/type/
different-from-base checks and the original four-variant runner.

The suite overlay explicitly passes nix-flake-patched = prev.nix-flake-patched
to check.nix. This is necessary because its output check has the same name;
automatic final-scope injection would otherwise recurse into the check itself.
Read the existing mkChecks fixed-point implementation to confirm this routing.
Scoped nix eval of checks.x86_64-linux.nix-flake-patched.drvPath succeeds and
returns the unchanged a3mp3m0kszc4hnn2s12rnarmkzz43mga regression derivation.
No build, formatter or runtime regression was run; diff --check passed. Only
three tests/ files were edited; the owner's flake.nix edit was preserved, and
the owner has now committed all four files as
`test(nix-flake-patched): simplify regression check arguments`. The complete
committed diff matches the reviewed staged change and the project is clean.
No post-commit build/test was run. The owner requested README synchronization,
now committed as `docs(readme): describe patched Nix outputs and test wiring`.

Also inspected the intervening complete package/dev-shell export commit: internal
groups are now treefmt (lisplens, elisp-autofmt), nix (nix-flake-patched), and
legacy (all directory-selected packages, exported). mkFlake applies treefmt and
nix overlays and provides devShells.nix with the patched binary first on PATH.
The root exports packages.nix as the patched package. pkgs.nix itself remains
unmodified. README now documents these group/output details, explicit shell selection, the
direct test argument and prev injection, as well as the existing patch exclusion
and Cabal project formatter. Source claims were checked against current committed
files. diff --check passed; no build/test/formatter ran. The full committed
README diff matches the reviewed staged documentation. Project worktree/index
are clean. This checkpoint grounds the inspected committed documentation and
implementation; no post-commit build/test was run. Await the next instruction.

The owner approved the standalone package plan, the name nix-flake-patched,
flake-check integration and 1800-second heavy builds. Use the five reference
repositories only for input topology; the owner explicitly replaced live consumer
integration with minimal synthetic flakes. No reference repository was changed.
The owner committed the reviewed delivery as
`feat(nix-flake-patched): add Nix with nested relative input fixes`.
All 11 committed file blobs and modes match the staged diff reviewed for the
commit draft; the project worktree/index were clean at that delivery. The owner reports manual
build/test success and supplied successful cached reruns before committing.
No checks were rerun merely to associate the now-committed source. The delivery
checkpoint associates that inspected project snapshot; its parent history was
already retained, and the newly associated delivery diff was fully reviewed.
The agent made no project commit, staging, root lockfile change, reference-repo
change or system Nix replacement. The core package delivery is complete; the
active interface follow-up is described above.

Pinned Nixpkgs (5adc50831c259f87faeb09ddf930d43597197473) provides nix_2_35 at
2.35.3 with appendPatches. Package overlay adds only nix-flake-patched. The two
patches stay separate: #4811 uses an active relative SourcePath ancestor stack
(accessor and canonical flake path, root seed, RAII cleanup, new/retained nodes),
while retaining the original non-relative FlakeRef guard. #14762 uses the unchanged
C++ hunk from PR #15982, commit 3337ecd3b0ce0dea6200364ccb2afd82f43a692f, selectively
refetching kept flakes with relative inputs. Upstream release-note/test hunks are
omitted in favor of local package tests. Both patches apply independently and
together to 2.35.3. Remove fixes independently when included in a future base.

Unmodified Nix reproduces both bugs. Both single-patch full packages and the final
combined full package built successfully using upstream appendPatches; upstream
unit/functional build gates remain enabled. The final package reports
nix (Nix) 2.35.3+2. Root legacyPackages.x86_64-linux.nix-flake-patched builds to
exactly the same derivation/output as the tested combined package at original
acceptance. The old export/default-Nix equality assertions were subsequently
removed at the owner's request; current tests retain base version/type and
different-from-base assertions.

The four-full-package matrix passed 106 isolated command outcomes, including
expected baseline failures (23 baseline/setup, 16 circular-only, 27 nested-only,
40 combined). Each variant/case has private local store/state/cache and disables
registry/substituters/user config; no host daemon or remote fixtures are used.
Tests verify isolation first, then same-source/cross-source repeated relative
paths, self/two-node/dotdot-alias/absolute cycles, shared siblings, fresh nested
locking, dependency-owned/root lock reuse, nested v1-to-v2 source updates preserving
an unrelated dependency, and root-only lock recreation. All expected true cycles
produce the cycle diagnostic, not timeout/unrelated errors. A separate final audit
confirmed symlink-directory inputs are rejected identically by upstream and combined
Nix before traversal; no symlink workaround was added.

Synthetic topology models nixos -> path:./pkgs -> emarccs -> org-texmacs and
pkgs -> git-agent-workflow, repeated personal-nixpkgs -> path:./pkgs and shared
follows. Cross-source edges use local file:// tarballs. Combined package passes
local-nixpkgs -v -L, nested targeted updates and root lock recreation. Assertions
check evaluated per-directory owner trees, relative nodes' original/locked paths
and parent input paths, plus unchanged source identities by declared input path
instead of generated node names. No real NixOS/editor/GAW builds are claimed.

The complete flake check passed with --no-write-lock-file -L --max-jobs 1 --cores 2
against tmp/nix-flake-patched-source. All 9 x86_64-linux check derivations evaluate;
the new functional check ran all 106 outcomes inside the Nix build sandbox and
existing checks passed/reused their outputs. Treefmt traversed 143 files, processed
137 and changed none. Other incompatible systems were skipped, not validated.
For original acceptance, the 143-file snapshot matched the project files and
modes before and after that validation; root export build/version and diff --check
passed. Source manifest/results/logs are incidental tmp artifacts, not required
for interpreting these distilled conclusions. At original acceptance new files were untracked, so the checked snapshot
explicitly included them without agent staging. They are now owner-staged and
normal Git Flake filtering includes them.

README describes usage/temporary status/regression cost and the direct
nix-flake-patched test argument. .gitignore narrowly admits this package's patches;
the owner subsequently changed root treefmt to exclude *.patch, which was preserved. Test dependencies flow through root/test
arguments; no cross-parent fixture imports or shared-library changes were made.

Resource history: an initial process disappeared after a possible owner-reported
OOM (not proven). The combined four-version build later hit its 1800-second timeout.
The owner explicitly authorized one version at a time with --max-jobs 1 --cores 2;
all three patched complete packages then succeeded within their individual limits.
Keep these conservative resource settings for future cold builds. Earlier review
item 6 was an already-planned prerequisite, not an additional requirement.
Initial validation checkpoints omitted project parents because the tested source
was uncommitted. The committed delivery is now associated after matching its
blobs/modes to the reviewed staged source; this does not claim post-commit tests.

### Passthru follow-up: verified

The owner requested carrying both patch files and the underlying unmodified Nix
in the package passthru. package.nix now defines baseNix and the ordered patches
once, exposing passthru.baseNix/passthru.patches and the standard top-level
baseNix/patches accessors. lib.extendDerivation preserves the upstream overriding
methods and propagates this metadata to each output without changing the build.
Tests obtain their base and single-patch inputs from the package; the root no
longer duplicates patch paths. README explains the accessors and test wiring.

Evaluation confirms the package drvPath/output are exactly unchanged from original
acceptance; top-level/passthru values match, output metadata exists, and appendPatches
and overrideScope remain functions. Scoped formatting of the three Nix files and
full root nix flake check --no-write-lock-file -L --max-jobs 1 --cores 2 passed.
The regression drvPath is unchanged, so its earlier 106 successful outcomes were
reused, not rerun; only the changed treefmt check rebuilt (143 traversed, 137
processed, no changes). Other systems remain unvalidated. User staging and existing
unstaged edits were preserved; that four-file follow-up was subsequently staged
by the owner.

### Remote #14762 patch source: owner-validated

The owner requested switching the upstream-identical patch to remote fetching,
but explicitly prohibited building for this change. package.nix now uses fetchpatch
with immutable commit URL
https://github.com/NixOS/nix/commit/3337ecd3b0ce0dea6200364ccb2afd82f43a692f.patch,
name fix-nested-relative-path.patch, includes = [ "src/libflake/flake.cc" ], and
hash sha256-c9BGEKrtwRw6+y8AtALfWgwXhuydASQEwTHu851Yi70=.
The local fix-nested-relative-path.patch was removed; #4811 remains local.
README explains the source distinction. passthru.patches still supplies both
sources to the tests; no test/root patch wiring change is needed.

To obtain a real hash without a Nix build/evaluation, downloaded the immutable
commit patch (identical to the previous PR download) and copied the existing
patchutils 0.3.3 binary from cache.nixos.org using nix copy, which does not build.
The pinned Nixpkgs fetchpatch explicitly uses patchutils_0_3_3. Applied its exact
lsdiff/sorted per-file filterdiff --strip=0 --clean and final -p1 include filtering
in tmp, then SHA-256/SRI hashed the 1309-byte result. Normalizing the former local
patch yielded exactly the same C++ diff. No fake hash was used. Read-only diff
--check passed. No nix build, evaluation, formatter or regression was executed.
The owner subsequently reports having manually run the actual package build and
tests successfully, followed by supplied cached reruns of:
- nix build -v -L .#legacyPackages.x86_64-linux.nix-flake-patched: exit 0.
- nix flake check: exit 0, all checks passed, running 0 flake checks (cache hits).
The remote-source regression derivation evaluates to
a3mp3m0kszc4hnn2s12rnarmkzz43mga-nix-flake-patched-regressions.drv, distinct from
the earlier local-patch check. Thus remove the pending-validation blocker; the
fresh execution is owner-reported, while the provided repeat logs directly show
successful cached acceptance rather than a fresh 106-operation run. Other
systems were omitted and remain unvalidated. No redundant agent build/test ran.

Read-only inspection confirms the owner also refactored package.nix to accept
{ fetchpatch, lib, nix } and use nix.appendPatches; overlay.nix explicitly passes
nix = final_.nixVersions.nix_2_35. passthru.baseNix = nix; patches remain exposed.
The existing test still asserts base.version == "2.35.3". The owner subsequently
committed all 11 delivery files. Their full blob/mode identities match the reviewed
staged diff, and project status was clean then. The delivery checkpoint associates the inspected
committed state; the earlier user-run validation remains pre-commit evidence,
not an independently repeated post-commit run.

## Groups: external overlays, include/exclude and documentation committed

The owner requests groups.<name>.overlays for packages.mkOverlays: a function
list defaulting to [], applied in list order before selected local overlays and
the final export extension. Exclusion and export paths remain local-directory
based; external overlays are group-local and export collision checks remain.
Scope: pkgs/lib/packages/default.nix validation/composition plus package-suite
tests; do not change overlay-tree discovery or extraArgs. Project and memory were
clean at start. Implementation now accepts only lists of functions, preserves
per-group configuration validation and prepends config_.overlays before the local
group extension and export. No discovery, constructor or selector change was made.

Added 14 package-suite cases using inline external overlays and existing fixtures:
explicit empty-list compatibility, ordered external/local composition, prev and
final dependencies, local precedence, group isolation (including an unused
throwing overlay), external-only derivations excluded from exports, exclusions
affecting only local paths, all-local-excluded exports, default/custom export
collisions, invalid list/member types and validation of invalid sibling groups.
Existing assertions and fixtures, including independent mkChecks acceptance,
remain unchanged. Only the implementation file and tests/suites/packages/cases.nix
were changed for this delivery. The owner staged and committed this delivery as
`feat(lib.packages): support external overlays in groups`; the inspected two-file
summary agrees with the reviewed scope.

The owner authorized both exact commands: timeout 120s nix fmt --
pkgs/lib/packages/default.nix tests/suites/packages/cases.nix, and timeout 120s
nix flake check --no-write-lock-file -L. Scoped formatting passed, followed by all
8 x86_64-linux checks (reports, three real checks, treefmt). Treefmt traversed 135
files, processed 131 and changed none. Other systems were skipped. diff --check
passed; lockfile and overlay-tree source are unchanged. Validation ran against
the dirty worktree before the owner committed the reviewed implementation.

The owner requested three sequential project commits: external overlays,
include/exclude selection, then README synchronization, updating current memory
after each owner commit and checkpointing finally. All three phases are complete;
project commits were owner-operated. include defaults directly to attrNames of the
already discovered local overlays, not null or an all sentinel; select include
then remove exclude. Explicit [] selects no locals. Validate both lists and all
names against local discovery, allow duplicates, retain local name order and
group isolation. External overlays stay outside these filters; export follows
the selected local tree. Implementation filters local overlays by membership then
exclusion without changing name order. Added 18 named tests covering subset/all/
empty/duplicate selection, exclusion priority and outside-include exclusions,
external-only groups, export paths, constructor laziness, group isolation,
invalid types/names/empty directories and sibling validation. Updated the old
unknown-field test to use unknown rather than newly supported include. Separate
authorization for scoped formatting and the full flake check was granted. Both
commands passed: x86_64-linux checks succeed, other systems skipped; only package
report and treefmt needed rebuilding, all other report/check derivations unchanged
from the external-overlay delivery. The owner approved staging and committed
`feat(lib.packages): select group overlays with include and exclude`; the two-file
summary matches the reviewed scope. Its committed source is the reviewed and
formatted implementation. No checks were rerun merely to attach a parent.
README now documents both group features: all four fields/defaults, inclusion
then exclusion, validation, ordering, group isolation, external-only cases, local
export paths and collision handling. Updated the consumer example and package
suite coverage description; diff --check passed. After explicit staging approval,
the owner committed `docs(readme): explain group overlay selection and composition`.
Its full committed diff matches the reviewed documentation update. This final
checkpoint associates that inspected project snapshot, which contains both API
extensions and their tests. No project files remain staged or unstaged. Other
systems/downstream acceptance remain unverified; await the next instruction.

## Cabal project formatter: committed, awaiting next instruction

The owner added cabal-project-fmt in pkgs/modules/fp/treefmt/default.nix and
requested a commit draft, current-memory update, then waiting for project HEAD
movement. The reviewed change uses haskellPackages.cabal-fmt with
--no-cabal-file and --inplace for **/cabal*.project and **/cabal.project.local.
Drafted `feat(treefmt): add a Cabal project formatter` in tmp/commit.md from that
diff. Polling observed HEAD move from the README documentation commit to the
owner's `feat(treefmt): add a Cabal project formatter` commit. Its full committed
diff matches the reviewed formatter addition; the project worktree is clean.
This checkpoint associates that inspected project snapshot. No formatter/build/
test was run. README's formatter table has not been expanded for these project
file patterns; no README edit was requested in this task. Await next instruction.

## Shared foundation: argument function, Lisp formatters and README committed

The owner committed `feat(flake): add mkFlake with shared modules and formatting
defaults`, then `refactor(flake): extract shared foundation into a local subflake`.
Subsequent owner commits integrate package overlays, scope gitignore to the new
layout, stop loading flake-parts' modules module, move legacy-package assembly
into the subflake, and simplify mkFlake argument handling. Current source and the
complete aggregate diff from the prior associated subflake snapshot were read.
Since then the owner committed the two Lisp packages, their treefmt integration,
and `refactor(lib.mkFlake): construct arguments through a function`. The owner
prefers refactor for that interface restructuring, allows uppercase in scopes,
and chose lib.mkFlake as a precise scope. Breaking API changes still warrant a
BREAKING-CHANGE footer independently of type. The complete aggregate source diff
and resulting source were inspected, not built. The owner subsequently committed
`docs(readme): describe the shared flake foundation`; its full committed diff
matches the agent's reviewed README update. This checkpoint associates that
inspected project snapshot. The agent ran no Nix command in this work.

The root consumes local-nixpkgs at path:./pkgs, with nixpkgs, flake-parts and
treefmt-nix following the root inputs; flake.lock records that local input without
changing upstream locked revisions. pkgs/flake.nix uses native flake-parts to
assemble its lib and export mkFlake before the root flake assembles itself. Root
calls inputs.local-nixpkgs.lib.mkFlake inputs.nixpkgs and passes that input's lib
as llib and the full local-nixpkgs input as lpkgs.
The root explicitly exports mkFlake, mergeAttrsRecursive, packages and tests;
the subflake lib also contains the internal overlays entry for repository tests.

Shared code moved unchanged from lib/ to pkgs/lib/, and the treefmt module from
modules/fp/treefmt/ to pkgs/modules/fp/treefmt/. Older paths elsewhere in memory
describe pre-move implementation history; use the new paths for current source.
mkFlake's current signature is nixpkgs: argsFun: module. It calls argsFun with
{ lib = nixpkgs.lib; } and asserts that the result is an attrset containing inputs
and moduleLocation, and any explicit specialArgs is an attrset. It no longer
accepts an args attrset directly. It assembles specialArgs with lib = nixpkgs.lib
and llib/lpkgs defaulting to {}, merges caller specialArgs with later-entry
overrides, then constructs flakeArgs while removing top-level llib/lpkgs. Root
uses the argument-function protocol. README documents the API and a usage example.
It loads treefmt-nix and the local treefmt module before the caller's module;
the former automatic flake-parts modules-module import is removed. The shared
treefmt configuration enables nixfmt, shfmt, prettier, fourmolu, cabal-fmt,
xmllint, ruff-format and taplo, plus custom lisplens format for root/nested *.scm
and elisp-autofmt for root/nested *.el. It provides a formatter/default check, forces default
excludes off, derives projectRootFile from moduleLocation and treats unmatched
files as fatal. There is no nonempty-excludes assertion. Root supplies its own
exclusion list. README now uses ./pkgs/lib for direct imports and the standalone
merge-test command, and distinguishes filesystem helpers from subflake mkFlake.

pkgs/pkgs/default.nix now organizes default and legacy groups through
llib.packages.mkOverlays. The owner intends these packages for flake modules
loaded through mkFlake. The wrapper defaults perSystem.nixpkgs.overlays to the
subflake's internal default group, defines that list option and forces the
per-system pkgs argument to import the supplied nixpkgs with that overlay list.
The subflake separately applies its legacy group and exports legacyPackages by
system; it no longer exports overlays. Root forwards lpkgs.legacyPackages.${system}
rather than applying the legacy overlay itself. A temporary touchup proposal
to hide root formatter/legacyPackages was not retained in current source.

The owner removed perSystem._module.args.lib = mkForce nixpkgs.lib because module
arguments already supplied by the module system or specialArgs take precedence
over config._module.args. mkForce controls option merging, not argument-source
selection. General upstream source confirmed the args.name-or-config._module.args
fallback and perSystem's separate evalModules call; do not assume all top-level
specialArgs directly propagate into perSystem. Sources consulted (not a pinned
dependency revalidation): https://github.com/NixOS/nixpkgs/blob/master/lib/modules.nix
and https://github.com/hercules-ci/flake-parts/blob/main/modules/perSystem.nix.

An owner-run nix flake check initially failed because root's legacy group had
already added pkgs.legacyPackages and tests/suites/packages/cases.nix:realPkgs_
appended another export-enabled fixture group. The guard correctly rejected
the repeated export name. Root now passes a separately imported clean Nixpkgs
as tests' pkgs argument. tests' lib argument still comes from the enclosing
per-system pkgs.lib; no further isolation change was made. Keep fixture export
checks and independent mkChecks acceptance intact. The owner later supplied two
successful nix flake show outputs for intermediate dirty states (x86_64-linux
checks resolved to derivations, other systems omitted); exact source snapshots
were not captured. This is evaluation evidence, not successful flake-check builds
or validation of the latest commit. Runtime/build/platform validation remains open.

The four package files under pkgs/pkgs/elisp-autofmt/ and pkgs/pkgs/lisplens/ are
now committed. elisp-autofmt installs upstream scripts/config and wraps Python
with Emacs and Pygments; lisplens 0.6.0 uses buildRustPackage. Both have overlay
entries and nix-update-script. No package builds or formatter smoke tests were
performed by the agent; do not treat source inspection as runtime verification.

README was audited against the committed implementation from its prior update
through the current source. It now covers the subflake layout/outputs, mkFlake
protocol, shared formatting defaults, packages/internal groups, migrated import
paths and test-pkgs isolation while preserving independent mkChecks acceptance.
The user explicitly requested the sequence edit README, request staging approval,
wait, draft commit message, wait for owner commit, then maintain GAW. That sequence
was followed: only README.org was staged after approval, the owner committed it,
and the project worktree is clean. Read-only diff --check passed; no build/test/
format command was run. No project source or lockfile was changed by the agent.
Await the next instruction.

## Remove duplicate overlay-tree injection: both steps implemented

The owner intends to wrap flake-parts/treefmt-nix as a common project foundation,
but requested no framework plan yet. Preparatory work must remove the independent
overlay-tree import where llib is already available. The owner split implementation
into two steps, committed the first as
`refactor(lib): centralize overlay aggregation access through llib`, then requested
the second. lib/default.nix now exposes
overlays.mkOverlays through llib; flake.lib explicitly exports only
mergeAttrsRecursive, packages and tests, so this helper is not exported by the
flake. The owner requires explicit exports rather than exclusion filtering.
flake.nix no longer imports or injects overlayTree through specialArgs.
The first commit included a temporary checks adapter, overlayTree = llib.overlays,
which kept the old tests entry compatible until the second step.

The owner committed the second step as
`test(lib): use llib for generic overlay aggregation tests`; its complete five-file
committed diff matches the reviewed implementation. tests/default.nix accepts
only llib, lib and pkgs, its scope no longer carries overlayTree, and the generic
overlay suite uses llib.overlays.mkOverlays for all nine calls. Removed the flake
adapter and synchronized README's tests entry signature. Fixtures, call arguments
and assertions are unchanged. Independent mkChecks acceptance in tests/test-api.nix
and the three real checks in tests/test-checks.nix are untouched; directChecks_
and the exact output-name guard remain at the root. The owner explicitly requires
tests/ to continue separately testing the test-assembly function. Do not replace
generic aggregation with packages.mkOverlays, which adds domain rules and lacks
implicitOverlays. Read-only diff review and git diff --check passed; no formatting,
evaluation, build or test was run. Runtime equivalence remains unverified.
The subsequent mkFlake wrapper and subflake delivery is described above.

## Package aggregation refactor: implemented and validated

The owner requested implementation of the reviewed package aggregation plan and
continuous GAW maintenance. See `memory/package-groups.md` for the adopted
contract, implementation and validation evidence. mkOverlays now supports groups
and directory-selected exports using one lazy description tree, including TeX
selection; public mkLegacyPackages is removed. Full flake checks and treefmt passed
on x86_64-linux against a source-only snapshot including untracked fixtures; all
128 snapshot files were compared with the current worktree and matched. Other
systems and downstream builds were not tested. The owner committed all 15 changed
files as `feat(lib): unify package aggregation with overlay groups`, with a
breaking-change footer for old API removal. All 128 committed file blobs and modes
match the reviewed, validated source snapshot exactly, and the project worktree
is clean. This checkpoint associates that inspected project commit. Validation
ran before commit against identical content; no checks were rerun solely for
provenance. No lockfile or consumer change was made. Await the next objective.

## Project purpose

This repository is a personal nixpkgs: a shared foundation for flake-based
projects to consume as an input where needed. Its adopted description is
`Personal nixpkgs`. Shared functions and a flake-parts/treefmt-nix mkFlake wrapper
are implemented; package overlay assembly, concrete Lisp packages and their
formatter integration are committed as described above.

The former NUR packaging role became obsolete after packaging moved to
`~/nixos.git`, according to the owner. Use **obsolete**, matching `nur_obsolete`.
Read `memory/obsolete-nur.md` for the old snapshot review and retention rationale.
Overall migration completeness and historical buildability remain unverified.

## Completed shared library

The owner has committed the shared-library baseline. The built-in aggregation
implementation has now been committed by the owner as
`feat(lib): add built-in Emacs and TeX Live aggregation rules`, including the
preparatory move from `lib/packages.nix` to `lib/packages/default.nix` and its
updated import. The committed diff was inspected and matches the staged candidate
reviewed before committing. An earlier checkpoint associates that inspected
project snapshot. The owner has now committed the generic extraction as
`refactor(lib): extract generic overlay tree aggregation`. Its committed diff
matches the reviewed and validated staged candidate, including the flat filename;
the project worktree was clean on inspection. An earlier checkpoint associates
that inspected snapshot. Validation ran before commit against the same content.
The owner has also committed public lib.tests as
`feat(lib): add test overlay aggregation and check extraction`. After detecting
HEAD movement, every file's blob and mode in the committed tree matched the
reviewed staged snapshot exactly (90 files), and the project worktree was clean.
An earlier checkpoint associates that inspected feature commit. Validation ran
before commit against the same content. The owner has now committed the test-suite migration below as
`test(lib): organize repository suites with lib.tests`. All 94 committed file
blobs and modes match the reviewed index snapshot exactly; the project worktree
was clean on inspection. An earlier checkpoint associates that inspected migration
commit. Validation ran before commit against the same content; no checks were
rerun just to establish provenance. No ordinary project commit was created by
the agent.

`lib.packages` exposes `mkOverlays`, `mkNixosModule` and
`mkHomeModule`. README.org documents their interfaces and directory conventions.
The original practice was inspected in `~/nixos/pkgs` and `~/emarccs`; their
library implementations matched this repository at the earlier comparison.
Runtime compatibility across all package-set mechanisms is not established.

`lib.mergeAttrsRecursive` accepts a named configuration argument
`{ allowOverrides ? false; }`, followed by a positional list of non-derivation
attribute sets. Shared ordinary attribute sets merge recursively. In strict
mode, repeated leaves conflict even when equal; set-versus-leaf collisions
also fail. Errors identify paths as JSON arrays, and all potential conflicts
are checked before returning the result while unique leaves remain lazy.
Functions and derivations are leaves. An empty input produces `{ }`.

When overrides are enabled, **later list entries win**. A leaf replaces an
entire earlier subtree. For example,
`[ { a.x = 1; } { a = 2; } { a.y = 3; } ]` produces `{ a.y = 3; }`.
This generic merge can combine repository-level libraries; leaf values are
not restricted to functions. The implementation uses builtins only.

## Tests and dependency boundary

`tests/default.nix` accepts `{ llib, lib, pkgs, overlayTree }` and returns
check derivations directly. Ordinary suites remain under tests/suites with
cases.nix, test-overlay.nix and local fixtures. The entry now supplies direct
API checks through mkChecks.checks and dependencies through mkChecks.args;
it no longer manually constructs a scope or composes overlays.

The root independently requires the exact complete output name set: existing
API checks plus mergeAttrsRecursive, overlays and packages. testApi and three
real API checks are defined independently of ordinary-suite discovery, then
supplied as existing checks. The standalone merge path remains a downward shim.
Cross-parent dependencies use parameters/scope; no ancestor-relative imports.

The committed constructor implementation has 217 named cases on x86_64-linux:
43 merge, 62 packages (including six real package-set evaluations), 51 generic
overlays and 61 tests API cases. The committed checks-only baseline had 184.
The expanded API suite directly exercises mkChecks, including its exact public
namespace, preserving initial checks, actual replacement and prev/final order,
final dependency resolution, explicit callPackage argument precedence, unexported
argument derivations, defaults, invalid retained values and packages-name
resolution. It no longer builds caller scopes via public tests.mkOverlays.
Three real writeText checks remain included.

The owner committed the checks/args implementation and mkOverlays removal as
`feat(lib): consolidate test assembly in mkChecks`. The complete committed diff
matches the final reviewed candidate (13 files), and the project worktree was
clean on inspection. An earlier checkpoint associates that inspected source.
The constructor implementation passed scoped nix fmt and
`timeout 120s nix flake check --no-write-lock-file --show-trace` after source
migration and the final fixture correction on x86_64-linux. All reports, three
real checks and treefmt passed; other systems were skipped. The merge report
and three real check drvPaths are unchanged, while overlay/package/API reports
reflect additional assertions. No lockfile or downstream repository changed.
See `memory/parameterized-overlays.md` for constructor implementation evidence and
`memory/overlay-tests-design.md` for the committed tests-side API history.
The owner committed it as `feat(lib): add parameterized overlay constructors`.
All 117 committed file blobs and modes match the reviewed index snapshot exactly;
the project worktree was clean on inspection. Validation ran before commit
against the same content, with no post-commit test rerun. This checkpoint
associates the inspected constructor commit. That constructor delivery is complete;
the subsequent package refactor is described above. Broader package-set/runtime
work remains deferred.

## Package-side design boundary

The owner considered moving overlay application into mkLegacyPackages,
passing external overlay inputs, retaining discovery metadata and exporting
an entire extended pkgs as legacyPackages. That proposal was initially deferred.
The owner later adopted the bounded groups/export design in
`memory/package-groups.md`, now committed and validated. Export only
directory-selected packages from final, not an entire extended package set;
keep mkOverlays public and remove mkLegacyPackages. No public selector/tree API
or inferred pkgs parameter was introduced.

## Overlay constructors: committed and validated

The owner superseded the mixed-format proposal and all four prior review
recommendations with a uniform constructor protocol. Every overlayTree-loaded
or implicit definition must use a constructor returning final: prev overlay;
only extraArgs and descendantOverlay are legal explicitly declared constructor
keys. Selective injection, defaulted declarations and laziness are required.
Only descendantOverlay owns descendants. No two-argument source compatibility
or package/test protocol mode is to be introduced. Public overlays remain
standard two-argument functions; ordinary final destructuring stays legal.

Read memory/parameterized-overlays.md for the full adopted contract, migration
scope and tests. packages.mkOverlays gains extraArgs; all source/fixture and
implicit definitions are migrated, including test entries. mkChecks keeps its
public API and args semantics, with constructor extraArgs defaulting to {}.
The later groups/export redesign is described in `memory/package-groups.md`.

The owner requested implementation and authorized staging/formatting/checks.
The implementation provides recursive selective injection and unknown-name errors,
public forwarding, 49 mechanical source migrations, 19 new fixture files and
33 new cases. TeX is wrapped at registration; extraction, namespace algorithms
and test scope semantics are unchanged. Runtime validation remains limited to
constructor argument names, with return shapes verified only by tests as chosen.

The first check found strict final destructuring recursing during fixed-point
assembly. That fixture now uses a concrete final value; this is ordinary Nix
strictness, not a restriction or workaround in the aggregator. After correction,
217 cases, three real checks and treefmt passed on x86_64-linux. README records
the source-protocol migration and the fixed-point caveat. All 74 intended paths
were committed by the owner. Complete committed-tree comparison matched the
reviewed 117-file index snapshot, with a clean worktree. This checkpoint
associates that commit; the preceding tests ran before commit against identical
content. No implementation work remains in this scope.

## Built-in aggregation rules: implemented and validated

Read `memory/package-aggregation-rules.md` for the contract and implementation
outcome. Root-child-name defaults now provide Emacs and TeX Live rules, with
explicit overlay precedence and unchanged generic scope,
extraction and module-discovery algorithms. Emacs owns descendant application;
TeX uses a local integration overlay followed by the generic namespace overlay.

TeX forwards same-name replacements declared by the current TeX subtree into
selection callbacks, while preserving forwarding of new names from other
overlays. Replacement applies at package selection time; already instantiated
environments are not automatically rebuilt. Nested selection merges preserve
unrelated siblings and treat derivations atomically. These bounds were adopted
during implementation planning rather than broadening all external replacements.

README and tests are synchronized. The built-in rule implementation is committed;
the generic-layer extraction is committed and preserves those behaviors.
No additional package-specific implementation is outstanding. The local
`~/nixos` and `~/emarccs` references were read only and remain unchanged.

Read `memory/backlog.md` for broader package-set support, real consumer builds,
runtime smoke tests and other platforms. These remain non-blocking deferred
work. Overall historical buildability and the complete packaging migration
remain unverified.

## Shared overlay layer and lib.tests

The generic layer is committed at `lib/overlay-tree.nix`; the package adapter
supplies implicit Emacs/TeX rules and a directory-capturing selector. The current
constructor implementation adds mkOverlays.extraArgs; extraction/module algorithms
remain unchanged. Namespace diagnostics use
the domain-neutral `overlays.mkOverlay` prefix.

The second delivery, public lib.tests, is implemented, documented, validated
and committed by the owner. Read `memory/overlay-tests-design.md` for the complete
contract and coverage. The current module is `lib/tests.nix`. The owner
corrected the earlier directory preference: packages uses a directory because
it has additional rule files; a single-file module should remain flat. The owner
committed the byte-identical move from `lib/tests/default.nix` and updated the
root import as `refactor(lib): flatten tests module into a single file`. Inspection
confirmed only that move and import changed, with a clean project worktree.
An earlier checkpoint associates the inspected refactor; tests were not rerun for this
path-only change. Root library assembly injects lib and overlayTree.
The committed lib.tests namespace now exposes only mkChecks; the owner requested
removing public tests.mkOverlays because tests need a controlled checks entry,
while overlay discovery/composition remains internal.
The owner then requested replacing mkChecks.scope with checks and args, both
defaulting to empty attrsets. The implemented API now builds its own
independent test fixed point, applies discovered overlays and preserves initial
check names using final values, alongside directory-selected derivations.
separator still defaults to "/". Dependencies must be passed explicitly in args,
including writeText when needed; pkgs members are not implicitly injected. Missing/non-derivation overlay
leaves are skipped; discovered namespaces must exist as non-derivation attrsets.
Factory relocation has no implicit path mapping. No registry, runner, helper
filter or arbitrary scope enumeration was added. args values are not exported
unless selected by a discovered path; initial check names must finish as
derivations. checks wins initial name collisions with args. Flattened discovered
checks win output-name collisions with retained initial checks.

The owner approved and requested the subsequent own-suite migration. It is now
implemented, validated and committed by the owner: three ordinary suites use
lib.tests, while testApi acceptance remains independently loaded. The flake now
imports the complete check set without per-suite wrapping. README documents the
new local layout, root guard and preserved standalone merge entry. No public
API or assertions were changed in that completed migration. The subsequent
checks/args API revision, public mkOverlays removal and related caller/test
updates are also validated and committed by the owner. Broader package-set/runtime
tests remain deferred.

## Memory conventions

Start here for current state, follow `memory/package-aggregation-rules.md` for
the reviewed migration contract, `memory/backlog.md` for deferred work and
`memory/obsolete-nur.md` for the obsolete NUR history. Entry skills describe only
how to read memory. Skill changes require separate checkpoints from memory.
Use `feat(skills)` for a newly available skill; scope library-driven test
integration as `test(lib)` even when its wiring lives in `flake.nix`.

For GAW checkpoint messages, choose the type from the actual knowledge or
workflow change. Do not default to `docs` merely because memory is written in
Markdown; reserve `docs` for documentation changes. The owner explicitly asked
to avoid overusing `docs` in GAW. This is a forward-looking convention, not an
instruction to rewrite existing checkpoint history.

Do not copy the associated project's type/scope into a GAW checkpoint by habit.
For a current-memory maintenance and handoff checkpoint, use a message such as
`chore(memory): record shared foundation handoff`; the checkpoint does not itself
refactor lib.mkFlake. The owner reverted the incorrectly classified checkpoint
and requested recreation with this corrected classification.

Checkpoint consequential findings and completed phases when they have recovery
value. Do not defer a warranted checkpoint merely because the owner did not
separately request one; the normal GAW memory loop is already authorized.
