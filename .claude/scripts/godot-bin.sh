#!/bin/bash
# godot-bin.sh — prints the path of the Godot binary to use, or nothing (exit 1).
#
# Candidates, in order: $GODOT_PATH, `godot` on PATH, then where
# install-tools.sh puts it: macOS ~/Applications/Godot*.app (and /Applications),
# Linux ~/.local/share/godot/<version>/godot, Windows (Git Bash)
# %LOCALAPPDATA%/Programs/Godot/<version>/Godot_*_console.exe (the console
# build, so output reaches the terminal). Newest version folder first.
#
# The wanted version is $GODOT_VERSION, else the "4.x" in the project's
# project.godot (config/features). The first candidate whose `--version`
# starts with it wins; with no candidate matching, or no wanted version, the
# first candidate found. $GODOT always wins when set.
# Paths may hold spaces (Windows user folders): every path stays quoted.

if [ -n "${GODOT:-}" ] && [ -x "$GODOT" ]; then echo "$GODOT"; exit 0; fi

want=${GODOT_VERSION:-}
if [ -z "$want" ] && [ -f project.godot ]; then
  want=$(sed -n 's/^config\/features=PackedStringArray("\([0-9][0-9.]*\)".*/\1/p' project.godot | head -1)
fi

cands=()
add() { [ -n "$1" ] && [ -f "$1" ] && [ -x "$1" ] && cands+=("$1"); }
# Newest first: reverse the glob order (lexical; version folders sort right
# within one minor series, which is what a project pins).
add_glob_rev() { local i; for (( i=$#; i>0; i-- )); do add "${!i}"; done; }

add "${GODOT_PATH:-}"
command -v godot >/dev/null 2>&1 && add "$(command -v godot)"
shopt -s nullglob
apps=("$HOME"/Applications/Godot*.app/Contents/MacOS/Godot /Applications/Godot*.app/Contents/MacOS/Godot)
add_glob_rev "${apps[@]}"
lin=("$HOME"/.local/share/godot/*/godot)
add_glob_rev "${lin[@]}"
if [ -n "${LOCALAPPDATA:-}" ] && command -v cygpath >/dev/null 2>&1; then
  wdir="$(cygpath -u "$LOCALAPPDATA")/Programs/Godot"
  win=("$wdir"/*/Godot_*_console.exe)
  add_glob_rev "${win[@]}"
  win=("$wdir"/*/Godot_*.exe)
  add_glob_rev "${win[@]}"
fi

[ ${#cands[@]} -gt 0 ] || exit 1
if [ -n "$want" ]; then
  for c in "${cands[@]}"; do
    case "$("$c" --version 2>/dev/null)" in "$want".*|"$want") echo "$c"; exit 0 ;; esac
  done
fi
echo "${cands[0]}"
