# Engine table

`engines.tsv` holds the Godot row: the default folders and commands for
`engine.name: Godot`. The hooks, helpers and skills read it instead of keeping
their own copy.

| Column | What it is | Read by |
|---|---|---|
| `engine` | The `engine.name` value, matched in any case | every reader |
| `code_root` | Where the game's code lives, unless `engine.code_root` says otherwise | `resolve_code_root` (`yaml-helper.sh`), `project-state.sh`, `write-guard.sh`, `content-count.sh` |
| `test_root` | Where the tests live, unless `engine.test_root` says otherwise | `resolve_test_root` (`yaml-helper.sh`) |
| `asset_root` | Where the assets live | `asset-scan.sh`, `content-count.sh` |
| `run`, `build`, `test`, `smoke` | The default commands. `-` where the command needs something only `/setup-engine` can ask for (the export preset `build` names) | skills, through `resolve_config --keys engine_row` (`test-run.sh` keeps its own copy of `test`) |

Skills read a row with `resolve_config --keys engine_row`. The files listed above
read the table through one reader, `.claude/scripts/engine-row.awk`.
`test-scaffold.sh` does not read it: it writes its own copy of the test paths, so
a change to `test_root` here must also be made there.

**Format.** Tab-separated, LF line ends, a header row first. A `-` is an empty
cell; no cell is left blank. Read it with `awk -F'\t'`: a bash `IFS` read merges
empty fields.
