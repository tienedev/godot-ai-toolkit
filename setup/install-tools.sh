#!/bin/bash
# install-tools.sh — installs what a game repo needs, on macOS, Linux and
# Windows (Git Bash, which Claude Code on Windows already requires).
#
# Usage: bash toolkit/setup/install-tools.sh <godot-version>     e.g. 4.8 or 4.7.2
#
# Installs only what is missing:
#   Godot <version>   the official build from github.com/godotengine/godot,
#                     SHA-512 checked, no admin rights needed:
#                       macOS    ~/Applications/Godot_<version>.app
#                       Linux    ~/.local/share/godot/<version>/godot (+ ~/.local/bin/godot)
#                       Windows  %LOCALAPPDATA%\Programs\Godot\<version>\
#   node, uv, jq, python3, (Windows) make
#                     macOS: Homebrew. Windows: winget, else choco, else scoop.
#                     Linux: uv from astral.sh (user space); node, jq and
#                     python3 are printed as commands to run (they need sudo).
#
# Exit: 0 everything present; 1 something missing (the message says how to fix
# it); 2 usage error; 3 tools were installed on Windows but this shell cannot
# see them yet: open a new terminal and run setup again.

set -u
VERSION=${1:-}
[ -n "$VERSION" ] || { echo "usage: install-tools.sh <godot-version>" >&2; exit 2; }
HERE=$(cd "$(dirname "$0")" && pwd)
ARCH=$(uname -m)
case "$(uname -s)" in
  Darwin) OS=mac ;;
  Linux) OS=linux ;;
  MINGW*|MSYS*|CYGWIN*) OS=windows ;;
  *) echo "✗ système non géré : $(uname -s)"; exit 1 ;;
esac
missing=0; reopen=0

say() { printf '%s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
py_ok() { python3 --version >/dev/null 2>&1 || python --version >/dev/null 2>&1; }
sha512() { if have sha512sum; then sha512sum "$1"; else shasum -a 512 "$1"; fi | awk '{print $1}'; }
unzip_to() { # unzip_to <zip> <dir>
  if have unzip; then unzip -q -o "$1" -d "$2"
  elif [ $OS = windows ]; then powershell.exe -NoProfile -Command "Expand-Archive -Force -LiteralPath '$(cygpath -w "$1")' -DestinationPath '$(cygpath -w "$2")'"
  else return 1; fi
}

# --- Godot -----------------------------------------------------------------
godot_ok() {
  local bin
  bin=$(GODOT_VERSION="$VERSION" bash "$HERE/../.claude/scripts/godot-bin.sh" 2>/dev/null) || return 1
  case "$("$bin" --version 2>/dev/null)" in "$VERSION".*) return 0 ;; esac
  return 1
}

install_godot() {
  local asset url sum tmp dest
  case "$OS-$ARCH" in
    # Up to 4.7 one universal build; from 4.8 one per CPU (picked below).
    mac-*) asset="Godot_v${VERSION}-stable_macos.universal.zip" ;;
    linux-x86_64) asset="Godot_v${VERSION}-stable_linux.x86_64.zip" ;;
    linux-aarch64|linux-arm64) asset="Godot_v${VERSION}-stable_linux.arm64.zip" ;;
    windows-x86_64) asset="Godot_v${VERSION}-stable_win64.exe.zip" ;;
    windows-aarch64|windows-arm64) asset="Godot_v${VERSION}-stable_windows_arm64.exe.zip" ;;
    *) say "✗ Godot : $OS/$ARCH non géré, installe Godot $VERSION à la main et exporte GODOT=<chemin>"; return 1 ;;
  esac
  url="https://github.com/godotengine/godot/releases/download/${VERSION}-stable"
  tmp=$(mktemp -d)
  curl -fsSL --retry 5 --retry-all-errors -o "$tmp/SHA512-SUMS.txt" "$url/SHA512-SUMS.txt" \
    || { say "✗ Godot $VERSION introuvable : $url/SHA512-SUMS.txt (version ou réseau ?)"; rm -rf "$tmp"; return 1; }
  if [ $OS = mac ] && ! grep -q " $asset\$" "$tmp/SHA512-SUMS.txt"; then
    case $ARCH in arm64|aarch64) asset="Godot_v${VERSION}-stable_macos.arm64.zip" ;;
      *) asset="Godot_v${VERSION}-stable_macos.x86_64.zip" ;; esac
  fi
  say "… téléchargement de Godot $VERSION ($asset)"
  curl -fsSL --retry 5 --retry-all-errors -o "$tmp/$asset" "$url/$asset" \
    || { say "✗ téléchargement impossible : $url/$asset (réseau ?)"; rm -rf "$tmp"; return 1; }
  sum=$(grep " $asset\$" "$tmp/SHA512-SUMS.txt" | awk '{print $1}')
  [ -n "$sum" ] && [ "$(sha512 "$tmp/$asset")" = "$sum" ] \
    || { say "✗ Godot : la somme SHA-512 ne correspond pas, fichier rejeté"; rm -rf "$tmp"; return 1; }
  mkdir -p "$tmp/x" && unzip_to "$tmp/$asset" "$tmp/x" || { say "✗ décompression impossible"; rm -rf "$tmp"; return 1; }
  case $OS in
    mac)
      dest="$HOME/Applications/Godot_${VERSION}.app"
      mkdir -p "$HOME/Applications"; rm -rf "$dest"; mv "$tmp"/x/*.app "$dest"
      xattr -dr com.apple.quarantine "$dest" 2>/dev/null ;;
    linux)
      dest="$HOME/.local/share/godot/$VERSION"
      mkdir -p "$dest" "$HOME/.local/bin"; mv "$tmp"/x/Godot_v* "$dest/godot"; chmod +x "$dest/godot"
      ln -sf "$dest/godot" "$HOME/.local/bin/godot" ;;
    windows)
      dest="$(cygpath -u "$LOCALAPPDATA")/Programs/Godot/$VERSION"
      mkdir -p "$dest"; mv "$tmp"/x/Godot_v* "$dest/" ;;
  esac
  rm -rf "$tmp"
  say "✓ Godot $VERSION installé dans $dest"
}

if godot_ok; then say "✓ Godot $VERSION déjà là"; else install_godot || missing=1; fi

# --- node, uv, jq, python, make ---------------------------------------------
need=""
have node || need="$need node"
have uv || need="$need uv"
have jq || need="$need jq"
py_ok || need="$need python"
[ $OS = windows ] && ! have make && need="$need make"

if [ -z "$need" ]; then
  say "✓ node, uv, jq, python$([ $OS = windows ] && echo ", make") déjà là"
elif [ $OS = mac ]; then
  if have brew; then
    say "… brew install$need"
    brew install $need || { say "✗ brew install$need a échoué"; missing=1; }
  else
    say "✗ Il manque$need et Homebrew n'est pas installé. Installe Homebrew (il demande ton mot de passe) :"
    say '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    say "  puis relance : bash setup.sh"
    missing=1
  fi
elif [ $OS = windows ]; then
  winget_id() { case $1 in node) echo OpenJS.NodeJS.LTS ;; uv) echo astral-sh.uv ;; jq) echo jqlang.jq ;; python) echo Python.Python.3.12 ;; make) echo ezwinports.make ;; esac; }
  choco_id() { case $1 in node) echo nodejs-lts ;; python) echo python3 ;; *) echo "$1" ;; esac; }
  for t in $need; do
    if have winget; then
      say "… winget install $(winget_id $t)"
      winget install --id "$(winget_id $t)" -e --silent --accept-package-agreements --accept-source-agreements >/dev/null \
        || { say "✗ winget install $(winget_id $t) a échoué"; missing=1; continue; }
    elif have choco; then
      say "… choco install $(choco_id $t)"
      choco install -y "$(choco_id $t)" >/dev/null || { say "✗ choco install $(choco_id $t) a échoué"; missing=1; continue; }
    elif have scoop; then
      say "… scoop install $t"
      scoop install "$t" >/dev/null || { say "✗ scoop install $t a échoué"; missing=1; continue; }
    else
      say "✗ $t manquant et ni winget, ni choco, ni scoop : installe-le à la main"; missing=1; continue
    fi
    reopen=1
  done
else
  for t in $need; do
    case $t in
      uv) say "… installation de uv (espace utilisateur)"
          curl -LsSf https://astral.sh/uv/install.sh | sh >/dev/null || { say "✗ installation de uv impossible"; missing=1; } ;;
      node) say "✗ node manquant : sudo apt install nodejs npm (ou l'équivalent de ta distribution)"; missing=1 ;;
      python) say "✗ python3 manquant : sudo apt install python3"; missing=1 ;;
      *) say "✗ $t manquant : sudo apt install $t"; missing=1 ;;
    esac
  done
fi

[ $missing = 1 ] && exit 1
if [ $reopen = 1 ]; then
  say ""
  say "Outils installés. Windows ne les voit pas encore dans ce terminal :"
  say "ferme-le, ouvre un nouveau terminal Git Bash (ou relance Claude Code), puis : bash setup.sh"
  exit 3
fi
exit 0
