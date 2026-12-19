---
name: prototype
description: "Asks a few questions picked from the genre, writes a one-page brief, builds a throwaway Godot prototype (2D or 3D) in its own project folder, runs and screenshots it before handover; or a paper prototype, or a quick spike. Ends on proceed, pivot or kill. Use when the user says make me a game, wants to try a game idea or mechanic, needs a quick spike, asks to change a prototype it made, or says they love or hate it."
argument-hint: "[what to make] [--path engine|paper] [--review full|lean|solo] [--spike]"
user-invocable: true
allowed-tools: Read, Glob, Grep, Write, Edit, Agent, AskUserQuestion, Bash(bash "*/.claude/skills/prototype/../../hooks/yaml-helper.sh" resolve_config *), Bash(bash .claude/scripts/references-save.sh *), Bash(bash .claude/scripts/godot-bin.sh), Bash(bash .claude/scripts/godot-shot.sh *), Bash(godot --version), Bash(godot --headless *), Bash(git rev-parse *), Bash(git init), Bash(git add prototypes/*), Bash(git add -- *), Bash(git commit -m *), Bash(git tag prototype/*), Bash(git status *), Bash(git diff *), Bash(git log *), mcp__godot__run_project, mcp__godot__get_debug_output, mcp__godot__stop_project, mcp__godot__get_project_info, Bash(bash .claude/scripts/ship-pr.sh *)
---

!`bash "${CLAUDE_SKILL_DIR}/../../hooks/yaml-helper.sh" resolve_config --keys review_mode,automation,workflow`

Resolved above — use as-is; `--review` overrides `review_mode` for this run. No
block → defaults in `.claude/docs/config-resolution.md`.

# Prototype

## Purpose

A throwaway build that answers one question, before any production code. "Make me a game" comes
here too: one round of questions picked from the genre's sheet, a one-page brief that keeps the
person's words, then a Godot prototype in its own project folder, `prototypes/<name>/`, 2D or 3D
as the brief says. It is run, its errors read and its screenshots looked at before it is handed
over. A paper prototype (rules and a play log) answers rules questions with no build at all.

Every route ends on PROCEED, PIVOT or KILL, or NOT ASSESSED when nobody has played the build.

Ask with the question tool. Without one, list the options numbered and end your turn to wait. The
question is the last thing in the reply: nothing after it. A skipped or dismissed question is
not an answer: ask again in plain text. Every ask follows
`.claude/docs/automation-modes.md` (collaborative asks always · guided major-only · autonomous
logs and proceeds; `automation_always_ask` categories always prompt).

## Before anything: Godot

Read `engine.name` from `project.yaml`. Absent, empty or `[TO BE CONFIGURED]` is not set; with
no `project.yaml` engine, read the engine line in `CLAUDE.md` the same way. **Not set:** say in
one line that every prototype is a Godot project and Godot is not set up yet, name
`/setup-engine godot` as the next step (then `/prototype` again: their words in this
conversation are kept), and stop. Set: run `godot --version` (no `godot` on the PATH: `bash
.claude/scripts/godot-bin.sh` prints the binary to use instead, and the commands below use it).
No binary at all: say so, and that the check before handover cannot run; the build goes on, and
the handover card names every check *not assessed*.

## Choose the route

| What is set | Route |
|---|---|
| `--spike` typed after the skill name, or a quick test picked at the questions | Spike Mode |
| A change asked for to a prototype already made, or a love-it or hate-it about it | Phase 6, its Changes and reactions |
| `--path paper` | Phases 1-9, the paper path |
| Anything else ("make me a game", an idea, a mechanic, `--path engine`) | Phases 1-9, the Godot path |

Ask no question to choose the route.

## Phase 1: Define the Question

**Read `references/1-question.md` now and follow it** — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Phase 1b: The questions and the brief

**Read `references/1b-brief.md` and `.claude/genres/chipsets.yaml` now, and follow the first.**
The brief it writes has the shape of `.claude/docs/templates/game-brief.md`.

## Phase 2: Load Concept Context

**Read `references/2-load-context.md` now and follow it** (its fallback is `.claude/docs/technical-preferences.md`) — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Phase 3: Choose the Prototype Path

**Read `references/3-choose-path.md` now and follow it** — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Phase 4: Plan the Prototype

**Read `references/4-plan.md` now and follow it** — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Phase 5: Implement

**Read `references/5-implement.md` and `references/5b-check.md` now, and follow the first** (it
names when the check runs) — this phase's steps are in those files, not here. Read them again if
the conversation was compacted or resumed during this phase.

## Phase 6: Handover and Playtest Debrief

**Read `references/6-debrief.md` now and follow it** — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Phase 7: Generate Prototype Report

**Read `references/7-report.md` and `.claude/docs/templates/prototype-report.md` now, and follow the first** — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Phase 8: Creative Director Review

**Read `references/8-cd-review.md` now and follow it** (the gates are in `.claude/docs/director-gates.md`) — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Phase 9: Summary and Next Steps

**Read `references/9-summary.md` now and follow it** — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Spike Mode

**Triggered by:** `--spike` typed after the skill name, "Mid-production spike" chosen in Phase 1,
or a quick test of one mechanic picked at the Phase 1b questions.

**Read `references/spike-mode.md` now and follow it** — this phase's steps are in that file, not here. Read it again if the conversation was compacted or resumed during this phase.

## Important Constraints

- Prototype code never imports from production source files, and production code never imports
  from `prototypes/`. Each prototype is its own Godot project; `prototypes/.gdignore` keeps the
  game's project from importing it (`.claude/rules/prototype-code.md`).
- Total effort is capped at 1 day: a concept prototype tests one mechanic, or one short slice of
  the game from start to end. If scope grows, stop and simplify the question.
- No polish beyond what the question needs: no menus, no music, no settings. A slice keeps its
  goal, its way to lose and a restart key.
- If stuck after 2 hours of iteration, reframe the question or switch paths.
- **3 PIVOT verdicts on the same concept force a KILL decision.** Ask: "Is this the right idea,
  or am I in the sunk cost trap?" A new concept prototyped fresh usually beats a fourth
  iteration of a struggling one.
- Building 2-3 different concept variants and keeping the best beats iterating one concept to
  death.
- On PROCEED, production code is written from scratch; the prototype's code is never refactored
  into production.
- **Networked or multiplayer games:** a local build cannot validate how a networked mechanic
  feels. Latency changes how combat, movement and prediction feel. Use a local build to learn
  whether the mechanic is *interesting*, never as evidence that it *feels good* under real
  network conditions; that needs real peers or simulated latency.
- Nothing the check runs judges fun: the handover says "Not yet played by a person" until
  someone has.
