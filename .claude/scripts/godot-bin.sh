#!/bin/bash
# godot-bin.sh — prints the path of the Godot binary to use, or nothing (exit 1).
#
# Candidates, in order: $GODOT, $GODOT_PATH, `godot` on PATH, then the macOS app
# folders (~/Applications, /Applications; newest name first) and
# ~/.local/share/godot/*/godot.
#
# The wanted version is $GODOT_VERSION, else the "4.x" in the project's
# project.godot (config/features). The first candidate whose `--version`
# starts with it wins; with no candidate matching, or no wanted version, the
# first candidate found. $GODOT always wins when set.
# Used by godot-shot.sh, godot-mcp.sh, install-tools.sh and the game Makefile.

if [ -n "${GODOT:-}" ] && [ -x "$GODOT" ]; then echo "$GODOT"; exit 0; fi

want=${GODOT_VERSION:-}
if [ -z "$want" ] && [ -f project.godot ]; then
  want=$(sed -n 's/^config\/features=PackedStringArray("\([0-9][0-9.]*\)".*/\1/p' project.godot | head -1)
fi

cands=""
add() { [ -n "$1" ] && [ -x "$1" ] && cands="$cands
$1"; }
add "${GODOT_PATH:-}"
command -v godot >/dev/null 2>&1 && add "$(command -v godot)"
for app in $(ls -d "$HOME"/Applications/Godot*.app /Applications/Godot*.app 2>/dev/null | sort -rV); do
  add "$app/Contents/MacOS/Godot"
done
for b in $(ls -d "$HOME"/.local/share/godot/*/godot 2>/dev/null | sort -rV); do add "$b"; done

first=""
while IFS= read -r c; do
  [ -n "$c" ] || continue
  [ -n "$first" ] || first=$c
  [ -n "$want" ] || break
  case "$("$c" --version 2>/dev/null)" in "$want".*|"$want") echo "$c"; exit 0 ;; esac
done <<EOF
$cands
EOF
[ -n "$first" ] && { echo "$first"; exit 0; }
exit 1
