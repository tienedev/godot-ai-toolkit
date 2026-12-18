#!/bin/bash
# game-setup.sh — everything a fresh clone of a game repo needs, on macOS,
# Linux and Windows (Git Bash). Idempotent: run it again after a pull or a
# toolkit update. Called by the game's own setup.sh, which sets:
#   GODOT_FULL       Godot version to install and require, e.g. 4.7.2
#   GDUNIT_VERSION   gdUnit4 tag for addons/gdUnit4, e.g. v6.2.3 (optional)
#
# Usage (from the game repo root): bash toolkit/setup/game-setup.sh [--no-install] [--doctor]
#   --no-install   do not install tools, only check them (CI, locked machines)
#   --doctor       only report what is missing
#
# Steps: tools -> link .claude/ and .mcp.json -> gdUnit4 -> Godot import -> report.
# Exit 0 ready; 1 something is missing (the report says what); 3 tools were just
# installed on Windows: open a new terminal and run setup again.

set -u
NO_INSTALL=0; DOCTOR=0
for a in "$@"; do case "$a" in --no-install) NO_INSTALL=1 ;; --doctor) DOCTOR=1 ;; esac; done
: "${GODOT_FULL:?GODOT_FULL is not set (set by setup.sh of the game)}"
TK=$(cd "$(dirname "$0")/.." && pwd)
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) OS=windows ;; Darwin) OS=mac ;; *) OS=linux ;; esac
export MSYS2_ARG_CONV_EXCL="res://"   # Git Bash must not rewrite res:// paths for Godot

say() { printf '%s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

doctor() {
  local ok=0 bin v
  bin=$(GODOT_VERSION="$GODOT_FULL" bash "$TK/.claude/scripts/godot-bin.sh" 2>/dev/null)
  if [ -z "$bin" ]; then say "✗ Godot $GODOT_FULL introuvable"; ok=1
  else v=$("$bin" --version 2>/dev/null)
    case "$v" in "$GODOT_FULL".*) say "✓ Godot $v" ;; *) say "✗ Godot $v : le projet veut $GODOT_FULL"; ok=1 ;; esac
  fi
  for t in git node npx uv; do have $t && say "✓ $t" || { say "✗ $t manquant"; ok=1; }; done
  if python3 --version >/dev/null 2>&1 || python --version >/dev/null 2>&1; then say "✓ python"; else say "✗ python manquant"; ok=1; fi
  have jq && say "✓ jq" || say "~ jq absent (optionnel)"
  have make && say "✓ make" || say "~ make absent : utilise bash setup.sh et les commandes du README"
  have claude && say "✓ claude" || say "~ claude absent : https://code.claude.com/docs/en/setup"
  [ -d addons/gdUnit4 ] && say "✓ gdUnit4" || { say "✗ addons/gdUnit4 manquant"; ok=1; }
  bash "$TK/setup/link.sh" --check >/dev/null 2>&1 && say "✓ toolkit relié (.claude/, .mcp.json)" || { say "✗ toolkit pas relié"; ok=1; }
  return $ok
}

if [ $DOCTOR = 1 ]; then doctor; exit $?; fi

say "== Outils"
if [ $NO_INSTALL = 0 ]; then
  bash "$TK/setup/install-tools.sh" "$GODOT_FULL"; rc=$?
  [ $rc = 3 ] && exit 3
fi

say "== Toolkit IA"
bash "$TK/setup/link.sh" || exit 1

if [ -n "${GDUNIT_VERSION:-}" ] && [ ! -d addons/gdUnit4 ]; then
  say "== gdUnit4 $GDUNIT_VERSION"
  tmp=$(mktemp -d)
  if curl -fsSL --retry 5 --retry-all-errors "https://github.com/MikeSchulze/gdUnit4/archive/refs/tags/$GDUNIT_VERSION.tar.gz" | tar -xz -C "$tmp"; then
    mkdir -p addons && mv "$tmp"/*/addons/gdUnit4 addons/gdUnit4 && say "✓ gdUnit4 $GDUNIT_VERSION installé"
  else say "✗ téléchargement de gdUnit4 impossible"; fi
  rm -rf "$tmp"
fi

GODOT_BIN=$(GODOT_VERSION="$GODOT_FULL" bash "$TK/.claude/scripts/godot-bin.sh" 2>/dev/null)
if [ -n "$GODOT_BIN" ] && [ -f project.godot ]; then
  say "== Import Godot (cache des classes, assets)"
  "$GODOT_BIN" --headless --path . --import >/dev/null 2>&1 || "$GODOT_BIN" --headless --path . --import 2>&1 | tail -5
fi

say "== État"
if doctor; then
  say ""
  say "✓ Prêt. Ouvre Claude Code à la racine du repo (cd $(pwd) && claude),"
  say "  accepte la confiance du dossier, puis tape /start."
  exit 0
fi
say ""
say "Il manque quelque chose (✗ ci-dessus). Corrige puis relance : bash setup.sh"
exit 1
