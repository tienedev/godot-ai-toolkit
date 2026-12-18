# Code Root Resolution

Shared procedure for any skill that reads, scans, counts or writes game source
files. **An unresolved code root means the check did not run.** This file gives
the resolution order.

`.claude/docs/directory-structure.md` is the authority for which directory holds
code. This file is the procedure for applying it.

## The roots

The code root is `src/`, the Godot row of the engine table,
`.claude/engines/engines.tsv`. Godot itself loads from `res://` anywhere under
the project root, so `src/` is a convention, not a constraint, and a project can
move it with `engine.code_root`. The hooks and helpers read the table; a skill
reads the row with `resolve_config --keys engine_row`.

## Resolution order

0. `engine.code_root` in `project.yaml` (never `project.local.yaml`): the
   project's own folder, such as `scripts` for a Godot project that keeps its
   code there, or `.` for a project that keeps its scripts at the root. It beats the engine's folder. A value that cannot be used — a folder
   that does not exist, one spelled with different capitals on disk, `..`, an
   absolute path, or a framework folder such as `docs` or `.claude` — makes the
   root **invalid**: it does **not** fall back to the engine's folder, because a
   typo that quietly read `src/` would scan nothing and look clean. An empty
   value, a `[...]` placeholder or YAML's null (`~`, `null`) is unset, not
   invalid.
1. `engine.name` from `project.local.yaml`, then `project.yaml`.
2. The legacy mirror: an `Engine:` line in
   `.claude/docs/technical-preferences.md`. A value of `[TO BE CONFIGURED]`
   does not count.
3. Derivation from the tree: a `src/` directory present means that is the root.
4. Otherwise: **unresolved.**

The hooks already implement exactly this as `resolve_code_root()` in
`.claude/hooks/yaml-helper.sh`. Skills must match its semantics so that a hook
and a skill never disagree about where the code lives.

## Unresolved does not default to `src/`

This is the rule the whole file exists for, and it is obligation 2 of
`.claude/rules/skill-authoring.md`: an absent value may not default to the
permissive one.

**For a read or scan:** report `NOT ASSESSED — code root unresolved` and say
which check did not run. Never report zero hits. For an invalid
`engine.code_root`, say `NOT ASSESSED — code root invalid` with the reason
`resolve_code_root` gives in its third field.

**A root of `.`** (the project root itself) never scans the framework's own
folders: `.claude`, `.git`, `production`, `design`, `docs`, `tests`,
`studio-tests`, `prototypes`, `tools`, `node_modules` and `dist`. The hooks use
`code_root_filter` and `code_root_find` from `yaml-helper.sh` for this; a skill
that globs the root leaves those folders out the same way.

A scan anchored to a root the project does not use matches nothing, and
**nothing is indistinguishable from a clean result.** A localization check finds
no hardcoded strings; a security scan finds no secrets; a content audit counts
no implemented content; a stage detector counts no source files and calls a
finished project greenfield. Every one of those reads as a pass. This has been
found repeatedly across skills and hooks, which is why the resolution lives in
one place now.

**For a write:** do not write. Report the unresolved root and stop.

Writing game code to the wrong root is worse than a false pass, because it
lands code where no reviewer, scan or test looks for it. Resolving the engine in order to pick a specialist agent is **not** the
same as resolving the code root — a skill can do the first correctly and still
write to the wrong directory.

## Applying it

Where a skill says `src/`, read it as *the code root* and substitute the table
above. Where a skill greps, glob the resolved root. Where a skill writes,
write under the resolved root (`src/<system>/`).
