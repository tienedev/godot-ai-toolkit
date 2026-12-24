# godot-ai-toolkit

Boîte à outils Claude Code pour faire des jeux **Godot 4** avec des agents IA :
75 skills, 39 agents, des hooks de garde-fous, des règles de code par dossier, et le
serveur MCP Godot pour que l'IA lance le jeu et le regarde.

Dérivé de [Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios)
v1.3.0 (MIT), réduit à Godot seul et maintenu ici de façon indépendante.

## Utilisation dans un jeu

Le toolkit ne s'utilise pas seul : un repo de jeu l'inclut comme sous-module `toolkit/`,
avec deux fichiers à sa racine, copiés depuis `setup/template/` :

- `setup.sh` : le seul point d'entrée, identique sur macOS, Linux et Windows (Git Bash,
  déjà requis par Claude Code sous Windows) : `bash setup.sh`.
- `.toolkit.env` : les versions du jeu (`GODOT_FULL=4.8`, `GDUNIT_VERSION=v6.2.3`).

```bash
git submodule add https://github.com/tienedev/godot-ai-toolkit.git toolkit
cp toolkit/setup/template/setup.sh toolkit/setup/template/.toolkit.env .
bash setup.sh
```

`setup.sh` récupère le sous-module puis lance `setup/game-setup.sh`, qui :

1. installe ce qui manque (`setup/install-tools.sh`) : Godot à la version exacte, sans
   droits admin et vérifié par SHA-512 ; node, uv, jq, python via Homebrew (macOS),
   winget/choco/scoop (Windows, plus `make`) ou les commandes à lancer (Linux) ;
2. met les fichiers Claude Code du toolkit dans le jeu (`setup/link.sh`) : liens
   symboliques sur macOS/Linux, copies sur Windows. Ils ne sont **jamais commités**
   (exclus localement via `.git/info/exclude`) et sont régénérés à chaque `setup.sh` ;
3. écrit `.mcp.json` pour cette machine (chemin de Godot, `cmd /c npx` sous Windows), avec
   les serveurs MCP que le jeu liste dans `.claude/mcp-servers.json` (même format, commité) ;
4. installe gdUnit4, importe le projet Godot, puis affiche ce qui manque.

Le jeu peut ajouter ses propres skills et agents à côté (dossiers réels, commités). Pour
remplacer un élément du toolkit par une version du jeu, lister son chemin
(ex. `.claude/skills/cut`) dans `.claude/toolkit-overrides`. `bash setup.sh --doctor`
dit ce qui manque sans rien changer.

La CI du toolkit (`.github/workflows/selftest.yml`) rejoue cette installation sur macOS,
Linux et Windows à chaque push, à partir de `setup/fixture-game/`.

Exemple complet : le repo [bajail](https://github.com/tienedev/bajail).

## Ce qui est dedans

| Dossier | Contenu |
|---|---|
| `.claude/skills/` | 75 skills : `/start`, `/next-step`, `/prototype`, `/brainstorm`, `/design-system`, `/dev-story`, `/code-review`, `/smoke-check`, `/sprint-plan`, `/patch-notes`, `team-*`… |
| `.claude/agents/` | 39 agents : directeurs (créa, technique, prod, art), leads, spécialistes, et 5 spécialistes Godot (GDScript, shaders, C#, GDExtension) |
| `.claude/hooks/` | Garde-fous : messages de commit, JSON des données, lecture des gros docs, push sur branche protégée, notifications macOS/Linux |
| `.claude/rules/` | Règles de code par dossier (`src/gameplay`, `src/ui`, `.tscn`, shaders, tests…) |
| `.claude/scripts/` | Outils des skills, dont `godot-shot.sh` (captures d'écran), `godot-bin.sh`, `with-timeout.sh` |
| `.claude/genres/` | Fiches par genre, utilisées par `/prototype` pour poser les bonnes questions |
| `setup/` | Installation dans un jeu : `game-setup.sh`, `install-tools.sh`, `link.sh` (écrit aussi `.mcp.json` avec [godot-mcp](https://github.com/Coding-Solo/godot-mcp), version épinglée), `template/`, `fixture-game/` |
| `project.yaml` | Modèle de configuration, copié une fois dans le jeu |
| `studio-tests/` | Tests des skills et agents eux-mêmes (`/skill-test`, `/skill-improve`) |

## Voir le jeu tourner

- **MCP `godot`** : `run_project`, `get_debug_output`, `stop_project`, `get_project_info`,
  création de scènes et de nœuds. Déclaré dans le `.mcp.json` que `setup/link.sh` écrit pour
  chaque machine.
- **Captures** : `bash .claude/scripts/godot-shot.sh res://scene.tscn <dossier> --at 1,30,60`
  enregistre des images précises via le Movie Maker de Godot (cadence fixe, donc
  reproductible ; `--all` pour toute une animation). Ouvre une fenêtre quelques secondes.

## Réglages

`project.yaml` est la source de vérité, `project.local.yaml` (non commité) les
préférences de chacun. Le réglage principal est `modes.rigor` :

- `minimal` : pas de GDD, un brief d'une page, une feature par session.
- `standard` : GDD à 5 sections, QA standard, relecture légère. **Recommandé pour une équipe.**
- `full` : 8 sections, relecture complète par les directeurs.

`/project-settings` affiche et modifie les réglages.

## Faire évoluer le toolkit

Un skill ou un agent s'améliore ici, jamais dans le repo d'un jeu. Après une
modification : `/skill-test static <skill>` et, si possible, `/skill-test spec <skill>`.
Les jeux récupèrent les changements avec `make toolkit-update`.

## Licence

MIT. Voir `LICENSE` (copyright de Claude Code Game Studios conservé).
