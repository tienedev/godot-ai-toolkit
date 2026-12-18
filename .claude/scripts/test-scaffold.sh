#!/usr/bin/env bash
# test-scaffold.sh — creates the files /test-setup scaffolds for a Godot
# project (gdUnit4), never overwriting one that exists, and prints per path
# whether it was created, already there or skipped, then the inputs it still needs.
#
# Replaces the file-by-file creation of a test setup: the README, the evidence
# folder's .gitkeep, the test folders, the CI workflow and the smoke-test seed.
#
# EMITS OBSERVATIONS, NOT A VERDICT (CLAUDE.md, "Helpers in .claude/scripts/").
# It reports what it did with each path and what is still missing; whether
# the project may advance a gate on the strength of it is the skill's call.
#
# Usage: bash .claude/scripts/test-scaffold.sh [godot] [--dry-run | --list] [--root DIR]
#          [--date YYYY-MM-DD]
#   godot           the engine (engine.name, in any case); optional, the only one
#   --dry-run       print what would be created (WOULD_CREATE), write nothing
#   --list          print the project-relative paths the scaffold creates, one
#                   per line and nothing else, whatever already exists (the
#                   write guard reads it for its never-overwrite rule)
#   --root DIR      the project; defaults to the repo this script is in
#   --date D        the setup date for the README (default: today)
#   -h, --help      this text
#
# Files, in this order (the skill's Phases 3 to 5):
#   tests/README.md, production/qa/evidence/.gitkeep,
#   tests/unit/.gitkeep, tests/integration/.gitkeep,
#   .github/workflows/tests.yml, tests/smoke/critical-paths.md
# The skill asks the two test folders to hold a .gdignore_placeholder file;
# Godot knows no such name (.gdignore would hide the folder from the editor and
# from the test runner), so they hold an empty .gitkeep, which keeps the empty
# folder in git.
# The README carries the setup date and the engine version (engine.version of
# project.local.yaml, then project.yaml). The CI workflow carries the full
# Godot version where engine.version has three numbers; a value that is not
# known stays as the skill writes it in square brackets and is listed as an
# input still needed. Local and CI commands are the skill's, and they differ
# (CI runs tests/unit and tests/integration, the local command runs
# everything under tests/); the README says so.
#
# Output: TSV.
#   engine <name>, mode write|dry-run, then per path
#   CREATED <path> | WOULD_CREATE <path> | EXISTS <path> | SKIPPED <path> <reason>
#   | FAILED <path> <reason>, then created (or would_create) <n>, exists <n>,
#   skipped <n> (and failed <n> when above 0), then
#   NEEDS <id> <file> <what> for each input still needed.
#   EXISTS means the path was there (a file, a folder or a link) and was not
#   touched. A file is written with the shell's noclobber on, so one that
#   appears between the check and the write is left alone too.
#
# Exit codes: 0 every path created or already there; 1 the root cannot be read;
# 2 usage error; 3 a path was skipped (its reason is in the row); 4 a file or
# folder could not be created (FAILED). Never prompts.
#
# bash 3.2 and BWK awk safe, no Python.

set -u
# Byte semantics for sed and the YAML reader.
LC_ALL=C
export LC_ALL

HERE="$(cd "$(dirname "$0")" && pwd)"
usage() { echo "test-scaffold: $1 (try --help)" >&2; exit 2; }
TAB=$(printf '\t')

ENGINE=""; MODE=write; ROOT_ARG=""; DATE_ARG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) [ "$MODE" != list ] || usage "--list and --dry-run cannot be combined"; MODE=dry-run; shift ;;
    --list) [ "$MODE" != dry-run ] || usage "--list and --dry-run cannot be combined"; MODE=list; shift ;;
    --root) [ $# -ge 2 ] || usage "--root needs a value"; ROOT_ARG="$2"; shift 2 ;;
    --root=*) ROOT_ARG="${1#--root=}"; shift ;;
    --date) [ $# -ge 2 ] || usage "--date needs a value"; DATE_ARG="$2"; shift 2 ;;
    --date=*) DATE_ARG="${1#--date=}"; shift ;;
    -h|--help) sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -?*) usage "unknown argument: $1" ;;
    *) [ -z "$ENGINE" ] || usage "one engine at a time, got $ENGINE and $1"; ENGINE="$1"; shift ;;
  esac
done
ENG=$(printf '%s' "${ENGINE:-godot}" | tr '[:upper:]' '[:lower:]')
[ "$ENG" = godot ] || usage "the engine is godot (engine.name), got $ENGINE"
if [ -n "$DATE_ARG" ]; then
  case "$DATE_ARG" in
    [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;;
    *) usage "--date takes YYYY-MM-DD, got $DATE_ARG" ;;
  esac
fi

if [ -n "$ROOT_ARG" ]; then
  cd "$ROOT_ARG" 2>/dev/null || { echo "test-scaffold: cannot read root $ROOT_ARG" >&2; exit 1; }
else
  cd "$HERE/../.." 2>/dev/null || { echo "test-scaffold: cannot reach the repo root" >&2; exit 1; }
fi

# The engine version, as project-state.sh reads project.yaml: the shared reader.
VER=""
if [ -f "$HERE/yaml-get.awk" ]; then
  for _yf in project.local.yaml project.yaml; do
    if [ -z "$VER" ] && [ -f "$_yf" ]; then
      VER=$(YG_PATH=engine.version awk -f "$HERE/yaml-get.awk" "$_yf")
    fi
  done
fi
# A version goes into file text: keep it to the characters a version has.
case "$VER" in ''|-|*[!A-Za-z0-9._+-]*) VER="" ;; esac

if [ -n "$VER" ]; then ENGTXT="Godot $VER"; else ENGTXT="Godot [version]"; fi
# Godot CI needs a full release such as 4.7.2; "4.7" is not one.
GODOTVER="[FULL GODOT VERSION, e.g. 4.7.2]"
case "$VER" in
  [0-9]*.[0-9]*.[0-9]*) GODOTVER="$VER" ;;
esac
DATE="${DATE_ARG:-$(date +%Y-%m-%d)}"

# ---------------------------------------------------------------------- paths
README=tests/README.md
EVID=production/qa/evidence/.gitkeep
CI=.github/workflows/tests.yml
SMOKE=tests/smoke/critical-paths.md
list_paths() {
  echo "$README"
  echo "$EVID"
  echo tests/unit/.gitkeep
  echo tests/integration/.gitkeep
  echo "$CI"
  echo "$SMOKE"
}
if [ "$MODE" = list ]; then
  list_paths
  exit 0
fi

# ------------------------------------------------------------------- contents
# Each file is a function printing it; @TOKENS@ are filled by render.
tpl_readme_godot() {
  cat <<'TPL_README_GODOT'
# Test Infrastructure

**Engine**: @ENGINE@
**Test Framework**: GdUnit4
**CI**: `.github/workflows/tests.yml`
**Setup date**: @DATE@

## Directory Layout

```
tests/
  unit/           # Isolated unit tests (formulas, state machines, logic)
  integration/    # Cross-system and save/load tests
  smoke/          # Critical path test list for /smoke-check gate
```

```
production/qa/
  evidence/       # Screenshot logs and manual test sign-off records
```

> **Manual evidence lives under `production/qa/evidence/`, not `tests/`** — that
> is where every consumer reads it.

## Running Tests

```bash
godot --headless --path . --import
godot --headless -s -d --remote-debug tcp://127.0.0.1:0 res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode
```

Run the import first: a fresh clone has no `.godot/` class cache, and a run
without one exits 1 (`GdUnitCmdTool.gd` did not load, so no test ran). Exit 0:
every test passed. Exit 100: a test failed. Exit 101: every test passed but a
test leaked nodes (a warning). Exit 103 or 104: gdUnit4 could not run. Exit 105:
a test script does not parse. A run that finds no tests prints `No test cases
found` and exits 0, which is not a pass. The folder is `addons/gdUnit4/` with a
capital U.

CI runs `tests/unit` and `tests/integration`; the command above runs every suite
under `tests/`.

## Installing GdUnit4

```
1. Open Godot → Asset Store (AssetLib before Godot 4.7) → search "GdUnit4" → install it
2. Enable the plugin: Project → Project Settings → Plugins → GdUnit4 ✓
3. Restart the editor
4. Verify: res://addons/gdUnit4/bin/GdUnitCmdTool.gd exists (capital U)
```

## Test Naming

Names follow the engine's language (`.claude/rules/test-standards.md`):
- **Godot**: file `[system]_[feature]_test.gd`, function `test_[scenario]_[expected]`
  — `combat_damage_test.gd` → `test_base_attack_returns_expected_damage()`

## Story Type → Test Evidence

| Story Type | Required Evidence | Location |
|---|---|---|
| Logic | Automated unit test — must pass | `tests/unit/[system]/` |
| Integration | Integration test OR playtest doc | `tests/integration/[system]/` |
| Visual/Feel | Screenshot + lead sign-off | `production/qa/evidence/` |
| UI | Retained screenshot of each screen touched | `production/qa/evidence/` |
| Config/Data | Smoke check pass | `production/qa/smoke-*.md` |

## CI

Tests run automatically on every push to `main` and on every pull request.
A failed test suite blocks merging.
TPL_README_GODOT
}

tpl_ci_godot() {
  cat <<'TPL_CI_GODOT'
name: Automated Tests

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    name: Run GdUnit4 Tests
    runs-on: ubuntu-latest
    # The action publishes its results as a check run. A new repository's
    # token is read-only, and without checks: write the job fails even when
    # every test passes. If you protect main, require the `Run GdUnit4 Tests` job
    # check, not `test-results`: that check run concludes success even when a
    # test fails.
    permissions:
      contents: read
      checks: write

    steps:
      - name: Checkout
        uses: actions/checkout@v7
        with:
          lfs: true

      # godot-version must be a full release such as 4.7.2 (`godot --version`
      # shows it); VERSION.md's "4.7" is not one. version: installed runs the
      # gdUnit4 committed in addons/ -- without it the action deletes that
      # copy and installs the latest release, which may not match your tests.
      - name: Run GdUnit4 Tests
        uses: godot-gdunit-labs/gdUnit4-action@v1
        with:
          godot-version: '@GODOTVER@'
          version: 'installed'
          paths: |
            tests/unit
            tests/integration
          report-name: test-results

      - name: Upload Test Results
        if: always()
        uses: actions/upload-artifact@v7
        with:
          name: test-results
          path: reports/
TPL_CI_GODOT
}

tpl_smoke() {
  cat <<'TPL_SMOKE'
# Smoke Test: Critical Paths

**Purpose**: Run these 10-15 checks in under 15 minutes before any QA hand-off.
**Run via**: `/smoke-check` (which reads this file)
**Update**: Add new entries when new core systems are implemented.

## Core Stability (always run)

1. Game launches to main menu without crash
2. New game / session can be started from the main menu
3. Main menu responds to all inputs without freezing

## Core Mechanic (update per sprint)

<!-- Add the primary mechanic for each sprint here as it is implemented -->
<!-- Example: "Player can move, jump, and the camera follows correctly" -->
4. [Primary mechanic — update when first core system is implemented]

## Data Integrity

5. Save game completes without error (once save system is implemented)
6. Load game restores correct state (once load system is implemented)

## Performance

7. No visible frame rate drops on target hardware (60fps target)
8. No memory growth over 5 minutes of play (once core loop is implemented)
TPL_SMOKE
}

render() {
  sed -e "s|@ENGINE@|$ENGTXT|g" -e "s|@DATE@|$DATE|g" -e "s|@GODOTVER@|$GODOTVER|g"
}
# content_of <path> -- the file's text, ready to write.
content_of() {
  case "$1" in
    "$README") tpl_readme_godot | render ;;
    "$CI") tpl_ci_godot | render ;;
    "$SMOKE") tpl_smoke ;;
    *) : ;;
  esac
}
# write_new <path> -- stdin becomes the file; fails (and writes nothing) if it exists.
write_new() {
  mkdir -p "$(dirname "$1")" 2>/dev/null || return 1
  ( set -C; cat > "$1" ) 2>/dev/null
}

# ----------------------------------------------------------------------- run
printf 'engine\t%s\n' "$ENG"
printf 'mode\t%s\n' "$MODE"
NCREATE=0; NEXIST=0; NSKIP=0; NFAIL=0
CREATED_LIST=""
while IFS= read -r p; do
  if [ -e "$p" ] || [ -L "$p" ]; then
    printf 'EXISTS\t%s\n' "$p"; NEXIST=$((NEXIST + 1)); continue
  fi
  if [ "$MODE" = dry-run ]; then
    printf 'WOULD_CREATE\t%s\n' "$p"; NCREATE=$((NCREATE + 1)); CREATED_LIST="$CREATED_LIST|$p|"; continue
  fi
  if content_of "$p" | write_new "$p"; then
    printf 'CREATED\t%s\n' "$p"; NCREATE=$((NCREATE + 1)); CREATED_LIST="$CREATED_LIST|$p|"
  else
    printf 'FAILED\t%s\tcould not create the folder or the file\n' "$p"; NFAIL=$((NFAIL + 1))
  fi
done <<EOF
$(list_paths)
EOF
if [ "$MODE" = dry-run ]; then printf 'would_create\t%d\n' "$NCREATE"; else printf 'created\t%d\n' "$NCREATE"; fi
printf 'exists\t%d\nskipped\t%d\n' "$NEXIST" "$NSKIP"
[ "$NFAIL" -eq 0 ] || printf 'failed\t%d\n' "$NFAIL"

# --------------------------------------------------------------------- needs
# A need belongs to a file this run creates (its placeholders are in it), or
# is a check of the project that no file of ours can satisfy.
made() { case "$CREATED_LIST" in *"|$1|"*) return 0 ;; esac; return 1; }
need() { printf 'NEEDS\t%s\t%s\t%s\n' "$1" "$2" "$3"; }
if made "$README" && [ -z "$VER" ]; then
  need engine_version "$README" "set the engine version on the Engine line (project.yaml has no engine.version)"
fi
if made "$CI" && [ "$GODOTVER" != "$VER" ]; then
  need godot_version "$CI" "replace [FULL GODOT VERSION, e.g. 4.7.2] with the full release (godot --version)"
fi
if [ ! -f addons/gdUnit4/bin/GdUnitCmdTool.gd ]; then
  need gdunit4 addons/gdUnit4/bin/GdUnitCmdTool.gd "install GdUnit4 (Asset Store, AssetLib before Godot 4.7, then enable the plugin); the folder has a capital U"
fi

[ "$NFAIL" -eq 0 ] || exit 4
[ "$NSKIP" -eq 0 ] || exit 3
exit 0
