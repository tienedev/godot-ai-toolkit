# Changelog

## Non publié

- `setup/link.sh` : un jeu peut déclarer ses propres serveurs MCP dans
  `.claude/mcp-servers.json` (commité, même format que `.mcp.json`) ; ils sont ajoutés au
  `.mcp.json` généré à côté de `godot`. `setup.sh --doctor` signale un serveur déclaré qui
  n'y est pas encore.

## 0.4.1 — 2026-12-19

- Force push : les règles `deny` de `.claude/settings.json` refusaient tout force push,
  y compris sur une branche de travail (impossible de pousser une branche rebasée avant
  sa PR). Elles sont retirées ; `validate-push.sh` bloque maintenant (exit 2) un push qui
  réécrirait ou supprimerait `main`, `master` ou `release/*` (`--force`,
  `--force-with-lease`, `-f`, `+refspec`, `--delete`, `:branche`, `--mirror`, `--all`
  avec force). Le force push sur toute autre branche passe.

## 0.4.0 — 2026-12-19

- Godot **4.8** par défaut (`setup/template/.toolkit.env`, `/setup-engine`, fixture).
- `setup/install-tools.sh` : Godot 4.8 ne publie plus de build macOS universel ; l'installeur
  prend le build Apple silicon ou Intel quand le universel n'existe pas.
- `docs/engine-reference/godot/` : section 4.7 → 4.8 (ruptures, API dépréciées,
  nouveautés), sourcée sur le guide de migration et les notes de version officiels.

## 0.3.1 — 2026-12-18

- `setup/link.sh` relie aussi `docs/engine-reference/` dans le jeu : les ~60 agents et
  skills qui lisent `docs/engine-reference/godot/` (notes Godot 4.5–4.7, après la date de
  connaissance des modèles) ne trouvaient rien dans un jeu.
- `project-coherence.sh` trouve l'éditeur via `godot-bin.sh` (les `commands.*` d'un jeu
  installé par `setup.sh` l'appellent).
- `VERSION.md` : version installée renseignée (4.7.2, installée par `setup.sh`).

## 0.3.0 — 2026-12-18

- Windows (Git Bash) en plus de macOS et Linux : installation de Godot, outils via
  winget/choco/scoop, copies au lieu de liens symboliques, `.mcp.json` avec `cmd /c npx`.
- Les fichiers du toolkit ne sont plus commités dans le jeu : `setup.sh` les génère
  (exclus localement de git). Remplacements explicites via `.claude/toolkit-overrides`.
- `setup/game-setup.sh`, `setup/template/` (setup.sh, .toolkit.env), `setup/fixture-game/`,
  `setup/mcp-probe.py`, CI `selftest` sur les trois systèmes.
- `.mcp.json` et `godot-mcp.sh` retirés du toolkit : `.mcp.json` est généré par machine.

## 0.2.0 — 2026-12-18

- `setup/install-tools.sh` : installe Godot (version exacte, SHA-512 vérifié), node, uv, jq.
- `godot-bin.sh` choisit la version de Godot du projet (`project.godot`) quand plusieurs sont installées.

## 0.1.0 — 2026-12-18

Première version, dérivée de Claude Code Game Studios v1.3.0 (MIT).

- Godot 4 seul : agents, docs de référence, templates, scripts et règles Unity, Unreal
  et web retirés (39 agents au lieu de 49). Le chemin « jeu navigateur » de `/prototype`
  est remplacé par un prototype Godot jetable dans `prototypes/<nom>/`.
- Serveur MCP godot-mcp (Coding-Solo, version 0.1.1 épinglée) via `.mcp.json`, activé
  par défaut.
- `godot-shot.sh` : captures d'écran d'une scène via le Movie Maker de Godot.
- `godot-bin.sh`, `with-timeout.sh` : détection du binaire Godot, timeout portable macOS.
- `setup/link.sh` : import du toolkit dans un jeu (sous-module et liens symboliques).
- Notifications macOS et Linux ; plus d'alerte de mise à jour du template d'origine.
