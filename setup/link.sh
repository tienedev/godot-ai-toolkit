#!/bin/bash
# link.sh — puts this toolkit's Claude Code files into a game repo that holds it
# as a submodule. Run from the game repo's root (setup.sh does it):
#   bash toolkit/setup/link.sh            install or refresh, then report
#   bash toolkit/setup/link.sh --check    report only; exit 1 if anything is off
#
# What it writes in the game repo (all of it machine-generated, never committed:
# the paths go into .git/info/exclude, which is local to the clone):
#   .claude/<dir>/<entry>   one entry per toolkit entry, for dir in agents,
#                           skills, rules, docs, hooks, scripts, genres, engines,
#                           plus .claude/settings.json and .claude/statusline.sh.
#                           macOS/Linux: symlinks. Windows: copies (symlinks need
#                           Developer Mode there). TOOLKIT_LINK_MODE=copy|symlink
#                           overrides.
#   .mcp.json               the godot MCP server, with this machine's Godot path
#                           and the right npx call (Windows needs `cmd /c npx`),
#                           plus the servers the game lists in
#                           .claude/mcp-servers.json (committed, same format as
#                           .mcp.json: {"mcpServers": {...}}).
#   .claude/.toolkit-managed  the list of what this script owns, so a refresh
#                           removes what the toolkit dropped and never touches
#                           the game's own files.
# A game-specific override of a toolkit entry: list its path, one per line, in
# .claude/toolkit-overrides (committed), e.g. `.claude/skills/cut`. A listed path
# is never placed, replaced or removed here: the game commits its own version.
# Any other file the game has at a toolkit path is left alone and reported. Copied once, then the game's own and
# committed: project.yaml, .claude/docs/technical-preferences.md.

set -u
CHECK=0; [ "${1:-}" = "--check" ] && CHECK=1

TK_ABS=$(cd "$(dirname "$0")/.." && pwd)
ROOT=$(pwd)
case "$TK_ABS" in "$ROOT"/*) TK=${TK_ABS#"$ROOT"/} ;; *) echo "run from the game repo root (the toolkit must be inside it)" >&2; exit 2 ;; esac
[ -d "$TK/.claude" ] || { echo "no $TK/.claude: is the submodule checked out? (git submodule update --init)" >&2; exit 2; }

case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) OS=windows ;; *) OS=unix ;; esac
MODE=${TOOLKIT_LINK_MODE:-}
[ -n "$MODE" ] || { [ $OS = windows ] && MODE=copy || MODE=symlink; }

DIRS="agents skills rules docs hooks scripts genres engines"
ROOT_FILES="settings.json statusline.sh"
ROOT_LINKS="docs/engine-reference"
COPY_ONCE=".claude/docs/technical-preferences.md project.yaml"
MANIFEST=".claude/.toolkit-managed"
MCP_VERSION="0.1.1"   # @coding-solo/godot-mcp, pinned: bump after reading its changelog
GAME_MCP=".claude/mcp-servers.json"
PYBIN=python3; "$PYBIN" --version >/dev/null 2>&1 || PYBIN=python

OVERRIDES=".claude/toolkit-overrides"
is_override() { [ -f "$OVERRIDES" ] && grep -qxF "$1" "$OVERRIDES"; }
is_copy_once() { case " $COPY_ONCE " in *" $1 "*) return 0 ;; esac; return 1; }
in_old_manifest() { [ -f "$MANIFEST" ] && grep -qxF "$1" "$MANIFEST"; }

# rel <from_dir> <to_path>: relative path between two paths under ROOT.
rel() {
  local from=$1 to=$2 up=""
  while [ "${to#"$from"/}" = "$to" ] && [ "$from" != "." ]; do from=$(dirname "$from"); up="../$up"; done
  [ "$from" = "." ] && echo "$up$to" || echo "$up${to#"$from"/}"
}

# Is <path> ours: in the last manifest, or a symlink into the toolkit (repos
# from before the manifest committed such links)?
ours() {
  in_old_manifest "$1" && return 0
  [ -L "$1" ] && case "$(readlink "$1")" in *"$TK"/*) return 0 ;; esac
  return 1
}

# Every toolkit entry we place: "<game path>|<toolkit path>"
entries() {
  local d e
  for d in $DIRS; do
    [ -d "$TK/.claude/$d" ] || continue
    for e in "$TK/.claude/$d"/* "$TK/.claude/$d"/.[!.]*; do
      [ -e "$e" ] || continue
      is_copy_once ".claude/$d/${e##*/}" && continue
      echo ".claude/$d/${e##*/}|$e"
    done
  done
  for f in $ROOT_FILES; do [ -e "$TK/.claude/$f" ] && echo ".claude/$f|$TK/.claude/$f"; done
  # Curated Godot API notes that agents read at docs/engine-reference/.
  for f in $ROOT_LINKS; do [ -e "$TK/$f" ] && echo "$f|$TK/$f"; done
}

problems=0; placed=0; own=0; removed=0; copied=0
new_manifest=""

if [ $CHECK = 1 ]; then
  while IFS='|' read -r dst src; do
    [ -n "$dst" ] || continue
    is_override "$dst" && { own=$((own + 1)); continue; }
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      ours "$dst" || { own=$((own + 1)); continue; }
      [ -e "$dst" ] || { echo "broken: $dst"; problems=$((problems + 1)); }
    else echo "missing: $dst"; problems=$((problems + 1)); fi
  done <<EOF
$(entries)
EOF
  [ -f .mcp.json ] || { echo "missing: .mcp.json"; problems=$((problems + 1)); }
  if [ -f .mcp.json ] && [ -f "$GAME_MCP" ]; then
    stale=$(GAME_MCP="$GAME_MCP" "$PYBIN" - <<'PY'
import json, os
try:
    want = json.load(open(os.environ["GAME_MCP"], encoding="utf-8"))["mcpServers"]
    have = json.load(open(".mcp.json", encoding="utf-8")).get("mcpServers", {})
    print(" ".join(n for n, s in want.items() if n != "godot" and have.get(n) != s))
except (ValueError, KeyError, AttributeError, TypeError):
    print("unreadable")
PY
)
    [ -z "$stale" ] || { echo "mcp servers of $GAME_MCP not in .mcp.json: $stale"; problems=$((problems + 1)); }
  fi
  for f in $COPY_ONCE; do [ -e "$TK/$f" ] && [ ! -e "$f" ] && { echo "missing: $f"; problems=$((problems + 1)); }; done
  printf 'toolkit\t%s\nmode\t%s\nown\t%s (game files that shadow the toolkit)\nproblems\t%s\n' "$TK" "$MODE" "$own" "$problems"
  [ $problems = 0 ] || { echo "fix: bash setup.sh"; exit 1; }
  exit 0
fi

# 1. Remove what we placed last time (it is regenerated below): a toolkit
#    entry that was renamed or deleted disappears with it.
if [ -f "$MANIFEST" ]; then
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    case "$p" in .claude/*|.mcp.json|docs/engine-reference) ;; *) continue ;; esac
    is_override "$p" && continue
    if [ -L "$p" ] || [ -e "$p" ]; then rm -rf "$p"; removed=$((removed + 1)); fi
  done < "$MANIFEST"
fi
# Symlinks into the toolkit from before the manifest existed.
for d in $DIRS; do
  for l in .claude/"$d"/* .claude/"$d"/.[!.]*; do
    [ -L "$l" ] || continue
    case "$(readlink "$l")" in *"$TK"/*) rm "$l"; removed=$((removed + 1)) ;; esac
  done
done
for f in $ROOT_FILES; do
  [ -L ".claude/$f" ] && case "$(readlink ".claude/$f")" in *"$TK"/*) rm ".claude/$f" ;; esac
done
[ -L .mcp.json ] && rm .mcp.json

# 2. Place every toolkit entry the game does not override.
while IFS='|' read -r dst src; do
  [ -n "$dst" ] || continue
  if is_override "$dst" || [ -e "$dst" ] || [ -L "$dst" ]; then own=$((own + 1)); continue; fi
  mkdir -p "$(dirname "$dst")"
  if [ "$MODE" = symlink ]; then ln -s "$(rel "$(dirname "$dst")" "$src")" "$dst"
  else cp -R "$src" "$dst"; fi
  new_manifest="$new_manifest$dst
"; placed=$((placed + 1))
done <<EOF
$(entries)
EOF

# 3. .mcp.json for this machine (unless the game committed its own).
if [ -e .mcp.json ] && ! in_old_manifest .mcp.json; then
  echo "note: .mcp.json is the game's own; the godot server is not added to it" >&2
else
  GODOT_BIN=$(bash "$TK/.claude/scripts/godot-bin.sh" 2>/dev/null)
  [ -n "$GODOT_BIN" ] || echo "note: Godot not found; .mcp.json has no GODOT_PATH (run setup.sh)" >&2
  [ $OS = windows ] && [ -n "$GODOT_BIN" ] && GODOT_BIN=$(cygpath -w "$GODOT_BIN")
  GODOT_BIN="$GODOT_BIN" OS="$OS" MCP_VERSION="$MCP_VERSION" GAME_MCP="$GAME_MCP" "$PYBIN" - <<'PY'
import json, os, sys
pkg = "@coding-solo/godot-mcp@" + os.environ["MCP_VERSION"]
if os.environ["OS"] == "windows":
    server = {"command": "cmd", "args": ["/c", "npx", "-y", pkg]}
else:
    server = {"command": "npx", "args": ["-y", pkg]}
if os.environ.get("GODOT_BIN"):
    server["env"] = {"GODOT_PATH": os.environ["GODOT_BIN"]}
servers = {"godot": server}
extra = os.environ["GAME_MCP"]
if os.path.isfile(extra):
    try:
        added = dict(json.load(open(extra, encoding="utf-8"))["mcpServers"])
        added.pop("godot", None)
        servers.update(added)
    except (ValueError, KeyError, TypeError) as e:
        print(f"note: {extra} ignored, it needs {{\"mcpServers\": {{...}}}} ({e})", file=sys.stderr)
with open(".mcp.json", "w") as f:
    json.dump({"mcpServers": servers}, f, indent=2)
    f.write("\n")
PY
  new_manifest="$new_manifest.mcp.json
"
fi

# 4. Copy-once files.
for f in $COPY_ONCE; do
  [ -e "$TK/$f" ] && [ ! -e "$f" ] || continue
  mkdir -p "$(dirname "$f")"; cp "$TK/$f" "$f"; copied=$((copied + 1))
done

# 5. Manifest and local git excludes.
mkdir -p .claude
printf '%s' "$new_manifest" > "$MANIFEST"
EXCL=$(git rev-parse --git-path info/exclude 2>/dev/null)
if [ -n "$EXCL" ]; then
  mkdir -p "$(dirname "$EXCL")"; touch "$EXCL"
  awk '/^# >>> godot-ai-toolkit/{skip=1} !skip{print} /^# <<< godot-ai-toolkit/{skip=0}' "$EXCL" > "$EXCL.tmp"
  { cat "$EXCL.tmp"
    echo "# >>> godot-ai-toolkit (generated by toolkit/setup/link.sh)"
    echo "/$MANIFEST"
    printf '%s' "$new_manifest" | sed 's|^|/|'
    echo "# <<< godot-ai-toolkit"; } > "$EXCL"
  rm -f "$EXCL.tmp"
fi

printf 'toolkit\t%s\nmode\t%s\nplaced\t%s\nown\t%s (game files that shadow the toolkit)\nrefreshed\t%s\ncopied\t%s\n' \
  "$TK" "$MODE" "$placed" "$own" "$removed" "$copied"
