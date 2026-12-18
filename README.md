# godot-ai-toolkit

Boîte à outils Claude Code pour faire des jeux **Godot 4** avec des agents IA :
75 skills, 39 agents, des hooks de garde-fous, des règles de code par dossier, et le
serveur MCP Godot pour que l'IA lance le jeu et le regarde.

Dérivé de [Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios)
v1.3.0 (MIT), réduit à Godot seul et maintenu ici de façon indépendante.

## Utilisation dans un jeu

Le toolkit ne s'utilise pas seul : un repo de jeu l'inclut comme sous-module.

```bash
git submodule add https://github.com/tienedev/godot-ai-toolkit.git toolkit
bash toolkit/setup/link.sh        # relie .claude/, .mcp.json, copie project.yaml
```

`setup/install-tools.sh <version>` installe ce qui manque sur la machine (Godot à la
version exacte, vérifié par SHA-512 ; node, uv, jq via Homebrew sur macOS).

`setup/link.sh` crée dans le jeu un lien par skill, agent, règle, hook et script du
toolkit. Le jeu peut ajouter ses propres skills à côté (dossiers réels) ; un fichier du
jeu portant le même nom qu'un élément du toolkit a la priorité. Les liens sont commités
dans le jeu : un `git clone --recurse-submodules` suffit pour que Claude Code les charge.
Relancer `link.sh` après chaque mise à jour du toolkit (le `make toolkit-update` du jeu
le fait).

Exemple complet : le repo [bajail](https://github.com/tienedev/bajail) et son `Makefile`.

Plateformes : macOS et Linux. Sous Windows, les liens symboliques demandent le mode
développeur et `git config core.symlinks true`.

## Ce qui est dedans

| Dossier | Contenu |
|---|---|
| `.claude/skills/` | 75 skills : `/start`, `/next-step`, `/prototype`, `/brainstorm`, `/design-system`, `/dev-story`, `/code-review`, `/smoke-check`, `/sprint-plan`, `/patch-notes`, `team-*`… |
| `.claude/agents/` | 39 agents : directeurs (créa, technique, prod, art), leads, spécialistes, et 5 spécialistes Godot (GDScript, shaders, C#, GDExtension) |
| `.claude/hooks/` | Garde-fous : messages de commit, JSON des données, lecture des gros docs, push sur branche protégée, notifications macOS/Linux |
| `.claude/rules/` | Règles de code par dossier (`src/gameplay`, `src/ui`, `.tscn`, shaders, tests…) |
| `.claude/scripts/` | Outils des skills, dont `godot-shot.sh` (captures d'écran), `godot-mcp.sh`, `godot-bin.sh`, `with-timeout.sh` |
| `.claude/genres/` | Fiches par genre, utilisées par `/prototype` pour poser les bonnes questions |
| `.mcp.json` | Serveur MCP [godot-mcp](https://github.com/Coding-Solo/godot-mcp) (version épinglée dans `godot-mcp.sh`) |
| `project.yaml` | Modèle de configuration, copié une fois dans le jeu |
| `studio-tests/` | Tests des skills et agents eux-mêmes (`/skill-test`, `/skill-improve`) |

## Voir le jeu tourner

- **MCP `godot`** : `run_project`, `get_debug_output`, `stop_project`, `get_project_info`,
  création de scènes et de nœuds. Lancé par `.claude/scripts/godot-mcp.sh`, qui trouve
  Godot tout seul (`$GODOT`, `godot` dans le PATH, ou `/Applications/Godot*.app`).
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
