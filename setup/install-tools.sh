#!/bin/bash
# install-tools.sh — installs what a game repo needs, without sudo where possible.
#
# Usage (from the game repo root, the Makefile does it):
#   bash toolkit/setup/install-tools.sh <godot-version>     e.g. 4.7.2
#
# Installs only what is missing:
#   Godot <version>   official build from github.com/godotengine/godot, SHA-512
#                     checked. macOS: ~/Applications/Godot_<version>.app.
#                     Linux: ~/.local/share/godot/<version>/ + ~/.local/bin/godot.
#   node, uv, jq      macOS: Homebrew. Linux: uv from astral.sh (user space);
#                     node and jq are printed as commands to run (need sudo).
#   python3           macOS: Homebrew when the system one does not run.
#
# Exit: 0 everything present; 1 something could not be installed (the message
# says which and how); 2 usage error.

set -u
VERSION=${1:-}
[ -n "$VERSION" ] || { echo "usage: install-tools.sh <godot-version>" >&2; exit 2; }
HERE=$(cd "$(dirname "$0")" && pwd)
OS=$(uname -s); ARCH=$(uname -m)
missing=0

say() { printf '%s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# --- Godot -----------------------------------------------------------------
godot_ok() {
  local bin
  bin=$(GODOT_VERSION="$VERSION" bash "$HERE/../.claude/scripts/godot-bin.sh" 2>/dev/null) || return 1
  case "$("$bin" --version 2>/dev/null)" in "$VERSION".*) return 0 ;; esac
  return 1
}

install_godot() {
  local asset url sums tmp
  case "$OS" in
    Darwin) asset="Godot_v${VERSION}-stable_macos.universal.zip" ;;
    Linux)  case "$ARCH" in
              x86_64) asset="Godot_v${VERSION}-stable_linux.x86_64.zip" ;;
              aarch64|arm64) asset="Godot_v${VERSION}-stable_linux.arm64.zip" ;;
              *) say "✗ Godot : architecture $ARCH non gérée, installe Godot $VERSION à la main"; return 1 ;;
            esac ;;
    *) say "✗ Godot : système $OS non géré (macOS ou Linux)"; return 1 ;;
  esac
  url="https://github.com/godotengine/godot/releases/download/${VERSION}-stable"
  tmp=$(mktemp -d)
  say "… téléchargement de Godot $VERSION ($asset)"
  curl -fsSL --retry 3 -o "$tmp/$asset" "$url/$asset" || { say "✗ téléchargement impossible : $url/$asset"; rm -rf "$tmp"; return 1; }
  curl -fsSL --retry 3 -o "$tmp/SHA512-SUMS.txt" "$url/SHA512-SUMS.txt" || { say "✗ sommes SHA-512 introuvables"; rm -rf "$tmp"; return 1; }
  sums=$(grep " $asset\$" "$tmp/SHA512-SUMS.txt" | awk '{print $1}')
  [ -n "$sums" ] && [ "$(shasum -a 512 "$tmp/$asset" | awk '{print $1}')" = "$sums" ] \
    || { say "✗ Godot : la somme SHA-512 ne correspond pas, fichier rejeté"; rm -rf "$tmp"; return 1; }
  (cd "$tmp" && unzip -q "$asset") || { say "✗ décompression impossible"; rm -rf "$tmp"; return 1; }
  if [ "$OS" = Darwin ]; then
    mkdir -p "$HOME/Applications"
    rm -rf "$HOME/Applications/Godot_${VERSION}.app"
    mv "$tmp/Godot.app" "$HOME/Applications/Godot_${VERSION}.app"
    xattr -dr com.apple.quarantine "$HOME/Applications/Godot_${VERSION}.app" 2>/dev/null
    say "✓ Godot $VERSION installé dans ~/Applications/Godot_${VERSION}.app"
  else
    mkdir -p "$HOME/.local/share/godot/$VERSION" "$HOME/.local/bin"
    mv "$tmp"/Godot_v* "$HOME/.local/share/godot/$VERSION/godot"
    chmod +x "$HOME/.local/share/godot/$VERSION/godot"
    ln -sf "$HOME/.local/share/godot/$VERSION/godot" "$HOME/.local/bin/godot"
    say "✓ Godot $VERSION installé (~/.local/bin/godot ; vérifie que ~/.local/bin est dans le PATH)"
  fi
  rm -rf "$tmp"
}

if godot_ok; then say "✓ Godot $VERSION déjà là"; else install_godot || missing=1; fi

# --- node, uv, jq, python3 -------------------------------------------------
if [ "$OS" = Darwin ]; then
  need=""
  have node || need="$need node"
  have uv || need="$need uv"
  have jq || need="$need jq"
  python3 --version >/dev/null 2>&1 || need="$need python"
  if [ -n "$need" ]; then
    if have brew; then
      say "… brew install$need"
      brew install $need || { say "✗ brew install$need a échoué"; missing=1; }
    else
      say "✗ Il manque$need et Homebrew n'est pas installé. Installe Homebrew (demande ton mot de passe) :"
      say '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
      say "  puis relance : make setup"
      missing=1
    fi
  else
    say "✓ node, uv, jq, python3 déjà là"
  fi
else
  if ! have uv; then
    say "… installation de uv (espace utilisateur)"
    curl -LsSf https://astral.sh/uv/install.sh | sh || { say "✗ installation de uv impossible"; missing=1; }
  fi
  for t in node jq python3; do
    have $t || { say "✗ $t manquant : sudo apt install ${t/node/nodejs} (ou l'équivalent de ta distribution)"; missing=1; }
  done
fi

exit $missing
