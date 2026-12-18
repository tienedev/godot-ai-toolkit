#!/bin/bash
# godot-bin.sh — prints the path of the Godot binary, or nothing (exit 1).
# Order: $GODOT, $GODOT_PATH, `godot` on PATH, then the usual macOS app folders
# (the newest version name wins). Used by godot-shot.sh, godot-mcp.sh and the
# game repo's Makefile. Set GODOT in your shell to pick another binary.
for c in "${GODOT:-}" "${GODOT_PATH:-}"; do
  [ -n "$c" ] && [ -x "$c" ] && { echo "$c"; exit 0; }
done
command -v godot >/dev/null 2>&1 && { command -v godot; exit 0; }
for app in $(ls -d "$HOME"/Applications/Godot*.app /Applications/Godot*.app 2>/dev/null | sort -rV); do
  [ -x "$app/Contents/MacOS/Godot" ] && { echo "$app/Contents/MacOS/Godot"; exit 0; }
done
exit 1
