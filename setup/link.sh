#!/bin/bash
# link.sh — wires this toolkit into a game repo that holds it as a submodule.
#
# Run from the game repo's root (the Makefile does it):
#   bash toolkit/setup/link.sh            link, then report
#   bash toolkit/setup/link.sh --check    report only; exit 1 if anything is off
#
# What it does in the game repo, idempotently:
#   .claude/<dir>/<entry>  one symlink per toolkit entry, for dir in agents,
#                          skills, rules, docs, hooks, scripts, genres, engines.
#                          The game repo can add its own entries next to them;
#                          a real file or folder of the game's own with the same
#                          name wins and is never touched.
#   .claude/settings.json, .claude/statusline.sh, .mcp.json
#                          symlinks to the toolkit's, unless the game has its own.
#   copied once, then the game's (never overwritten):
#                          .claude/docs/technical-preferences.md (written by
#                          /setup-engine), project.yaml
#   stale links            symlinks into the toolkit whose target is gone
#                          (a skill the toolkit removed) are deleted.
#
# Symlinks are committed in the game repo, so a clone with submodules works
# without running this; run it after every toolkit update.

set -u
CHECK=0; [ "${1:-}" = "--check" ] && CHECK=1

TK_ABS=$(cd "$(dirname "$0")/.." && pwd)
ROOT=$(pwd)
case "$TK_ABS" in "$ROOT"/*) TK=${TK_ABS#"$ROOT"/} ;; *) echo "run from the game repo root (the toolkit must be inside it)" >&2; exit 2 ;; esac
[ -d "$TK/.claude" ] || { echo "no $TK/.claude: is the submodule checked out? (git submodule update --init)" >&2; exit 2; }

DIRS="agents skills rules docs hooks scripts genres engines"
COPY_ONCE=".claude/docs/technical-preferences.md project.yaml"
ROOT_LINKS=".claude/settings.json .claude/statusline.sh .mcp.json"

added=0; ok=0; own=0; removed=0; copied=0; problems=0

is_copy_once() { case " $COPY_ONCE " in *" $1 "*) return 0 ;; esac; return 1; }

# rel <from_dir> <to_path>: relative path from a dir to a path, both under ROOT.
rel() {
  local from=$1 to=$2 up=""
  while [ "${to#"$from"/}" = "$to" ] && [ "$from" != "." ]; do
    from=$(dirname "$from"); up="../$up"
  done
  [ "$from" = "." ] && echo "$up$to" || echo "$up${to#"$from"/}"
}

link() { # link <game path> <toolkit path>
  local dst=$1 src=$2 want
  want=$(rel "$(dirname "$dst")" "$src")
  if [ -L "$dst" ]; then
    if [ "$(readlink "$dst")" = "$want" ]; then ok=$((ok + 1)); return; fi
    case "$(readlink "$dst")" in *"$TK"/*) ;; *) own=$((own + 1)); return ;; esac
    [ $CHECK = 1 ] && { echo "wrong link: $dst"; problems=$((problems + 1)); return; }
    rm "$dst"
  elif [ -e "$dst" ]; then own=$((own + 1)); return
  fi
  [ $CHECK = 1 ] && { echo "missing: $dst"; problems=$((problems + 1)); return; }
  mkdir -p "$(dirname "$dst")"; ln -s "$want" "$dst"; added=$((added + 1))
}

for d in $DIRS; do
  [ -d "$TK/.claude/$d" ] || continue
  for e in "$TK/.claude/$d"/* "$TK/.claude/$d"/.[!.]*; do
    [ -e "$e" ] || continue
    name=$(basename "$e"); dst=".claude/$d/$name"
    is_copy_once "$dst" && continue
    link "$dst" "$e"
  done
  # stale links into the toolkit
  for l in .claude/"$d"/* .claude/"$d"/.[!.]*; do
    [ -L "$l" ] || continue
    case "$(readlink "$l")" in *"$TK"/*) ;; *) continue ;; esac
    [ -e "$l" ] && continue
    [ $CHECK = 1 ] && { echo "stale: $l"; problems=$((problems + 1)); continue; }
    rm "$l"; removed=$((removed + 1))
  done
done

for f in $ROOT_LINKS; do
  [ -e "$TK/$f" ] && link "$f" "$TK/$f"
done

for f in $COPY_ONCE; do
  [ -e "$TK/$f" ] || continue
  [ -e "$f" ] && continue
  [ $CHECK = 1 ] && { echo "missing copy: $f"; problems=$((problems + 1)); continue; }
  mkdir -p "$(dirname "$f")"; cp "$TK/$f" "$f"; copied=$((copied + 1))
done

printf 'toolkit\t%s\nlinked\t%s new, %s ok\nown\t%s (game files that shadow the toolkit)\nremoved\t%s stale\ncopied\t%s\n' \
  "$TK" "$added" "$ok" "$own" "$removed" "$copied"
[ $CHECK = 1 ] && [ $problems -gt 0 ] && { echo "problems	$problems (run: make link)"; exit 1; }
exit 0
