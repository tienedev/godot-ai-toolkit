#!/bin/bash
# godot-shot.sh — screenshots of a running Godot scene, for an agent to look at.
#
# godot-mcp runs a project and returns its debug output but takes no picture.
# This uses Godot's built-in Movie Maker: the scene runs at a fixed frame rate
# (so the frames are the same on every run) and every frame is written as a
# PNG. The frames asked for are kept, the rest deleted.
#
# Needs a display: Movie Maker renders, so it cannot run with --headless. A
# window opens for the few seconds the capture lasts.
#
# Usage: bash .claude/scripts/godot-shot.sh <scene> <out_dir> [options]
#   <scene>          res:// path or a path relative to the project (.tscn)
#   <out_dir>        folder for the PNGs (created; existing shot-*.png removed)
#   --at LIST        frames to keep, comma separated (default: 30). A frame
#                    is 1/fps s, so at the default 30 fps, 30 = after 1 s
#   --fps N          fixed frame rate (default 30)
#   --size WxH       window size (default 1280x720)
#   --project DIR    the Godot project (default: nearest folder up from the
#                    current one holding project.godot)
#   --all            keep every frame (animation checks)
#   -h, --help       this text
#
# Prints one line per kept file: `shot<TAB><frame><TAB><path>`, then
# `log<TAB><path>` for Godot's output. Exit codes: 0 done; 1 Godot not found or
# no project; 2 usage error; 3 Godot ran but wrote no frame (read the log).
#
# Godot binary: see godot-bin.sh ($GODOT overrides).

set -u

usage() { sed -n '2,29p' "$0" | sed 's/^# \{0,1\}//'; }

SCENE=""; OUT=""; AT="30"; FPS=30; SIZE="1280x720"; PROJECT=""; ALL=0
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --at) AT="${2:-}"; shift 2 ;;
    --fps) FPS="${2:-}"; shift 2 ;;
    --size) SIZE="${2:-}"; shift 2 ;;
    --project) PROJECT="${2:-}"; shift 2 ;;
    --all) ALL=1; shift ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) if [ -z "$SCENE" ]; then SCENE="$1"; elif [ -z "$OUT" ]; then OUT="$1"; else echo "extra argument: $1" >&2; exit 2; fi; shift ;;
  esac
done
[ -n "$SCENE" ] && [ -n "$OUT" ] || { usage >&2; exit 2; }
case "$FPS" in ''|*[!0-9]*) echo "--fps must be a number" >&2; exit 2 ;; esac
case "$SIZE" in [0-9]*x[0-9]*) ;; *) echo "--size must be WxH" >&2; exit 2 ;; esac

BIN=$(bash "$(dirname "$0")/godot-bin.sh")
[ -n "$BIN" ] || { echo "Godot not found: set GODOT=/path/to/godot" >&2; exit 1; }

if [ -z "$PROJECT" ]; then
  d=$PWD
  while [ "$d" != "/" ] && [ ! -f "$d/project.godot" ]; do d=$(dirname "$d"); done
  [ -f "$d/project.godot" ] && PROJECT=$d
fi
[ -n "$PROJECT" ] && [ -f "$PROJECT/project.godot" ] || { echo "no project.godot found (use --project)" >&2; exit 1; }
PROJECT=$(cd "$PROJECT" && pwd)

case "$SCENE" in res://*) ;; *) SCENE="res://${SCENE#./}" ;; esac

if [ "$ALL" = 1 ]; then LAST=$(( FPS * 2 )); [ "$AT" != "30" ] && LAST=${AT##*,}
else
  LAST=0; for f in $(echo "$AT" | tr ',' ' '); do
    case "$f" in ''|*[!0-9]*) echo "--at takes frame numbers" >&2; exit 2 ;; esac
    [ "$f" -gt "$LAST" ] && LAST=$f
  done
fi

mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
rm -f "$OUT"/shot-*.png
TMP=$(mktemp -d "${TMPDIR:-/tmp}/godot-shot.XXXXXX")
LOG="$OUT/godot-shot.log"

# A native Windows Godot (Git Bash) needs Windows paths, and res:// left alone.
native() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
export MSYS2_ARG_CONV_EXCL="res://"

# --quit-after counts frames; one more than the last frame wanted.
"$BIN" --path "$(native "$PROJECT")" --resolution "$SIZE" --fixed-fps "$FPS" \
  --write-movie "$(native "$TMP")/f.png" --quit-after $(( LAST + 1 )) "$SCENE" >"$LOG" 2>&1

ls "$TMP"/f*.png >/dev/null 2>&1 || { echo "log	$LOG"; rm -rf "$TMP"; echo "Godot wrote no frame: see $LOG" >&2; exit 3; }

keep() { # frame number -> file Movie Maker wrote (f00000030.png)
  src=$(printf '%s/f%08d.png' "$TMP" "$1")
  [ -f "$src" ] || return
  dst=$(printf '%s/shot-%05d.png' "$OUT" "$1")
  mv "$src" "$dst"; printf 'shot\t%s\t%s\n' "$1" "$dst"
}
if [ "$ALL" = 1 ]; then
  i=0; while [ $i -le "$LAST" ]; do keep $i; i=$((i + 1)); done
else
  for f in $(echo "$AT" | tr ',' ' '); do keep "$f"; done
fi
rm -rf "$TMP"
printf 'log\t%s\n' "$LOG"
