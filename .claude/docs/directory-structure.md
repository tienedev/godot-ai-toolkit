# Directory Structure

```text
/
├── CLAUDE.md                    # Master configuration
├── project.yaml                 # Machine-readable project config — engine, modes, stage (source of truth)
├── .claude/                     # Agent definitions, skills, hooks, rules, docs
├── src/                         # Game source code (the code root, see below)
├── assets/                      # Game assets (art, audio, vfx, shaders, data)
├── design/                      # Game design documents (gdd, narrative, levels, balance)
├── docs/                        # Technical documentation (architecture, api, postmortems)
│   └── engine-reference/        # Curated engine API snapshots (version-pinned)
├── tests/                       # Game test suites (unit, integration, performance, playtest)
├── tools/                       # Build and pipeline tools (ci, build, asset-pipeline)
├── prototypes/                  # Throwaway prototypes (outside the code root)
├── production/                  # Production management (sprints, milestones, releases)
│   ├── session-state/           # Ephemeral session state (active.md — gitignored)
│   └── session-logs/            # Session audit trail (gitignored)
└── studio-tests/                # QA for the skills/agents themselves — /skill-test, /skill-improve
```

## The code root

The code root is `src/` and the test root is `tests/` (`tests/unit/`,
`tests/integration/`). Godot loads from `res://` anywhere under the project
root, so these are conventions: `engine.code_root` and `engine.test_root` in
`project.yaml` move them. **Resolve the code root before writing any source
file** (`.claude/docs/code-root-resolution.md`); a path shown as `src/…` reads
as *"the code root"*.

The defaults are the Godot row of `.claude/engines/engines.tsv`.

Read `tests/unit/[system]/` (or `integration/`) anywhere as the test root plus `[System]/`.
