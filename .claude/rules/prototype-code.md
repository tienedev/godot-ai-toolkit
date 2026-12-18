---
paths:
  - "prototypes/**"
---

# Prototype Code Standards

A prototype under `prototypes/` is throwaway code that answers one question: a concept
prototype (`prototypes/<name>/`), a spike (`prototypes/<name>-spike-<date>/`) or a vertical slice
(`prototypes/<name>-vertical-slice/`). A paper prototype is a rules document and a play log.

## Every prototype
- Each prototype lives in its own subdirectory, and a built one is its own Godot project: its
  own `project.godot`, main scene and scripts, opened with `godot --path prototypes/<name>`
- `prototypes/.gdignore` (an empty file) stays in place, so the game's own Godot project never
  imports the prototypes, their scripts or their `class_name`s
- Each file that can hold a comment starts with the PROTOTYPE - NOT FOR PRODUCTION header
- No production code may reference or import from `prototypes/`, and a prototype never loads
  from the game's `res://`
- A prototype must not modify files outside `prototypes/`, and is never deployed or shipped as
  it is. The exceptions are `/prototype`'s own records: `design/game-brief.md`, pasted images
  saved to `references/`, and `production/session-state/active.md`

## Standards

Standards are intentionally relaxed to maximize iteration speed. The goal is learning, not
production quality.

### What's Allowed
- Hardcoded values (no need for data-driven config). The feel numbers (speeds, timings,
  damage) sit as consts at the top of the script that uses them, so a change after play is
  one line
- Minimal or no doc comments
- Simple architecture (no dependency injection required)
- Autoloads and global state
- Copy-pasted code (no need for abstraction)
- Debug output left in place
- Placeholder art and audio (primitive meshes, `ColorRect`s, debug shapes)
- Quick-and-dirty solutions

### What's Still Required
- Every prototype has a `README.md` with:
  - What hypothesis is being tested
  - How to run the prototype (`godot --path prototypes/<name>`)
  - Current status (in-progress / concluded)
  - Findings (updated when prototype concludes; `REPORT.md` or `SPIKE-NOTE.md` holds them
    once written)
- It parses and runs with no errors before it is handed over (`/prototype`'s check)

### When a prototype succeeds
If a prototype validates a concept and the feature moves to production:
1. The prototype code is NOT migrated directly — it is rewritten to production standards
2. The prototype's findings (`README.md`, `REPORT.md`) inform the production design document
3. The prototype directory is preserved for reference but never extended

### Cleanup
Concluded prototypes should be archived or deleted after findings are captured.
Never let prototype code grow into production code through incremental "cleanup."
