#!/bin/bash
# Installe tout ce qu'il faut pour travailler sur ce jeu : macOS, Linux, Windows
# (Git Bash, déjà requis par Claude Code sous Windows).
#   bash setup.sh             installer, ou remettre à jour après un pull
#   bash setup.sh --doctor    voir ce qui manque, sans rien changer
# Les versions (Godot, gdUnit4) sont dans .toolkit.env.
cd "$(dirname "$0")" || exit 1
set -a; . ./.toolkit.env; set +a
if [ -f .gitmodules ] && git rev-parse --git-dir >/dev/null 2>&1; then
  git submodule update --init --recursive toolkit \
    || { echo "✗ impossible de récupérer toolkit/ : vérifie ton accès GitHub (gh auth login)"; exit 1; }
fi
[ -f toolkit/setup/game-setup.sh ] || { echo "✗ toolkit/ est vide : git submodule update --init"; exit 1; }
exec bash toolkit/setup/game-setup.sh "$@"
