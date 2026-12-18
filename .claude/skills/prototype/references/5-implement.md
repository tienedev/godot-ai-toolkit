# /prototype — Phase 5: Implement

> Part of `/prototype`. `SKILL.md` names when to read this file; the settings it
> resolved and the rules under its later headings still apply here.

## Phase 5: Implement

After Build it, the folder is already agreed. Otherwise ask: "May I create the
prototype at `prototypes/<name>/` and begin implementation?"

### Engine path: the Godot project

`prototypes/<name>/` is its own Godot project, never part of the game's:

- `prototypes/.gdignore`: an empty file, written when missing, so the game's own
  project never imports the prototypes (`.claude/rules/prototype-code.md`).
- `project.godot`: `config_version=5`, the name, `run/main_scene="res://main.tscn"`,
  `config/features` with the pinned Godot version (`engine.version` in `project.yaml`), a
  1280x720 window, and the input actions the controls need (or add them from code with
  `InputMap.add_action` at startup). 3D uses the Forward+ renderer; 2D may use
  Compatibility.
- `main.tscn` and `main.gd`: a small root scene whose script builds the rest in
  `_ready()` (nodes from code keep the `.tscn` files tiny and hand-written text
  valid). The `godot` MCP server's `create_scene`, `add_node` and `save_scene` may make
  the scenes instead.
- 2D or 3D as the brief's Look says. Placeholder art: primitive meshes
  (`BoxMesh`, `CapsuleMesh`) with plain materials in 3D, `Polygon2D` or `ColorRect`
  shapes in 2D, each enemy kind with its own outline and colour, lit and framed as the
  Look line asks; a `WorldEnvironment` with a sky or a colour, never the default void.
- The slice the brief's Build order step 1 names, with its goal, its way to lose and a
  restart key. The feel numbers (speeds, timings, damage) are consts at the top of the
  script that uses them.
- `README.md`: the hypothesis, how to run it (`godot --path prototypes/<name>`, or open
  `project.godot` in the editor), the controls, status in-progress.
- GDScript, statically typed where it costs nothing; the API is the pinned version's
  (`docs/engine-reference/godot/`), never from memory where they differ.

Every script begins with:

```
# PROTOTYPE - NOT FOR PRODUCTION
# Question: [Core question being tested]
# Date: [Current date]
```

In each file's own comment syntax: `#` in GDScript, `//` in C# and `.gdshader`,
`<!-- … -->` in Markdown. A header in another language's syntax is a parse error, not a
label. The scene, resource and project files Godot writes are exempt.

Standards are intentionally relaxed:

- Hardcode values freely
- Use placeholder assets (primitive meshes, colored shapes, debug draws)
- Skip error handling entirely
- Use the simplest approach that works
- Copy code rather than importing from production
- No architecture, no patterns, no abstractions

**Do not add polish.** No menus, no music, no settings, no tutorial text unless the
tutorial IS the mechanic being tested. Every addition beyond the hypothesis is waste.

**Then check it before anyone plays it:** `references/5b-check.md`, then Phase 6.

**Playtesting tip:** If you have access to anyone who hasn't seen the game —
friends, family, strangers online — watching them play without explanation gives
far better signal than testing it yourself. Watch silently; don't guide them.
Confusion is data. Ask one question after: "What was confusing?" Not "Did you
like it?"

**No external testers available?** Use rotation: if you built system A, you're a
naive tester for system B. In a two-person team this works well. Solo developer?
Step away for 2-3 days before playing fresh — you won't have perfect first-impression
signal, but you'll surface the worst blockers. Another option: play your own
prototype as a speedrun (force yourself through it in 5 minutes without stopping
to fix things) — the friction you feel is what strangers will hit.

**Want more granular UX data?** Ask the tester to **think aloud** as they play —
narrate their thoughts in real time: "I'm pressing space... nothing happened... is
that the jump key?" This surfaces confusion the moment it happens rather than
waiting for a post-play debrief. Best for UI/UX and onboarding clarity. Silent
observation is still better for testing raw feel; think-aloud changes how people
play slightly but gives much richer data about why they're confused.

**Testing AI, NPC, or complex system behavior before writing the code?** Use the
**Wizard of Oz** technique: one person plays normally while a second person secretly
controls the NPC, enemy, or system behavior in real time — making the decisions a
human would make, not an algorithm. The player believes it's automated. This lets
you validate whether your AI design *feels right* before writing a single line of
pathfinding or decision tree code. When you observe what responses the human
controller naturally produces, you learn exactly what the AI needs to do.

### Paper path: document + log

Write `prototypes/<name>/rules.md` (the game rules) and
`prototypes/<name>/play-log.md` (a simulated session walking
through one complete play cycle step by step with dice rolls, decisions, and
outcomes narrated). Then Phase 6.

---
