# Changelog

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
