# /setup-engine — Section 2: Guided Mode

> Part of `/setup-engine`. `SKILL.md` names when to read this file; the settings it
> resolved and the rules under its later headings still apply here.

## 2. Guided Mode (No Arguments)

**In this file:**

- A Godot project already there
- Check for existing game concept
- Project shape

The engine is Godot. Guided mode settles the version and collects the project
shape that Sections 5 and 5.5 need.

### A Godot project already there

- **`engine.version` is set** in `project.yaml`: say which version it is and carry
  on with it, as if `/setup-engine godot <that version>` had been typed. Moving to
  another version is `/setup-engine upgrade`.
- **No version set, but a `project.godot` is on disk:** read the
  `config/features` line (`PackedStringArray("4.7", ...)`) for the major.minor it
  was saved with. Say what you found and carry on with that version.

Otherwise the version is 4.8 (Section 3 checks it against what is installed).

### Check for existing game concept
Read the design artifact for the resolved tier (see **Tier awareness** above), by
section: list its headings with `bash .claude/scripts/md-section.sh list <file>` and read only
the ones you need with `md-section.sh extract <file> "<heading>"`:
- **`standard` / `full`**: read `design/gdd/game-concept.md` if it exists —
  extract genre, scope, platform targets, art style, team size.
- **`minimal`**: read `design/game-brief.md` if it exists — extract genre,
  scope, platform, and art direction from its fields. Its absence is **expected**
  at `minimal` (the brief is authored *after* engine setup in the minimal path), so
  do not treat a missing brief as a gap.

### Project shape

Ask only what the concept or brief did not already answer:

1. **2D or 3D?**
2. **Target platforms?** Options: `PC` / `PC + Web export` / `PC + Console` /
   `Mobile` / `Several`. Console export needs a third-party porting partner;
   say so if the user picks it.
3. **Primary input?** (keyboard/mouse, gamepad, touch, or mixed)

Record the answers: Section 5 derives Input & Platform from them and Section 5.5.1
derives `rendering` and `physics`.

---
