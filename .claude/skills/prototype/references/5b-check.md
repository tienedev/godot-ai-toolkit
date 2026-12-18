# /prototype — Phase 5b: The check before handover

> Part of `/prototype`. `references/5-implement.md` names when to read this file.

**In this file:** 1 The rows · 2 Run them · 3 Fix once · 4 The brief checklist · 5 Record

A few cheap fixed checks before anyone plays it: the scripts parse, the project runs with no
errors, screenshots of play were looked at against the brief, and the brief's words are built.
About 5 minutes in all. It is a smoke test, not a judgement of fun or difficulty: the person's
play after the handover is that check. Write no robot player, and never tune the challenge by a
script.

`<p>` is `prototypes/<name>`; `godot` is the binary `SKILL.md` found.

## 1. The rows

| # | Row | Passes when |
|---|---|---|
| 1 | parse | every `.gd` file prints `ok:` in the parse check |
| 2 | runs | a headless run of the main scene ends with no `SCRIPT ERROR` or `ERROR:` line, and the MCP run's debug output has none either |
| 3 | shot | screenshots of play are on disk in `<p>/evidence/`, and you looked at each |
| 4 | brief words | every look, view and reference word in In your words shows in a shot, or is listed as missed with why |

## 2. Run them

1. **Import, then parse** (the import builds the class cache `class_name` needs):

   ```bash
   godot --headless --path <p> --import
   godot --headless --path <p> -s "$(pwd)/.claude/scripts/godot-parse-check.gd" -- res://main.gd res://<each other .gd>
   ```

2. **A headless run:** `godot --headless --path <p> --quit-after 300` (300 frames, about 5
   seconds of play with no input). Read every line.
3. **An MCP run:** `run_project` on the `godot` server with `projectPath` the absolute path of
   `<p>`, wait a few seconds, `get_debug_output`, then `stop_project`. This is the windowed run:
   rendering and shader errors that a headless run does not reach show here. The `godot` server
   not connected: the row says `runs: headless only (the godot MCP server is not connected)`, never
   a full pass.
4. **Screenshots:** `bash .claude/scripts/godot-shot.sh res://main.tscn <p>/evidence --project <p>
   --at 30,150`: the first second and the fifth. When the hook needs a state no idle run reaches
   (an enemy in view, a hit landing), write a small `res://shot_<state>.tscn` that instances
   the main scene and sets that state up, and shoot it the same way into
   `<p>/evidence/<state>/`. `godot-shot.sh` needs a display: with none it exits non-zero, and the row is *not assessed* with
   its message.

Read each shot with the Read tool before writing a word about it.

## 3. Fix once

- **A parse failure, a `SCRIPT ERROR`, an `ERROR:` line:** fix.
- **The shot against the brief's Look and references:** 2D or 3D and the camera as named, every
  figure drawn, no two enemy kinds with one outline, lit and framed (a grey void around a grey
  box is a fix: a `WorldEnvironment`, a ground, a light, the palette's colours).
- **A blank or black shot:** the camera, the light or the scene is wrong: fix.
- **A brief word missing from every shot:** build it, or list it as missed with why.

One fix round, with section 4's fixes in it, then every row once more. What still fails goes on
the handover card as "Still broken: <row>: <what>". Never change the game so a check can pass,
and never debug the check's own scripts.

## 4. The brief checklist

Every Features item, First minute sentence, Challenge sentence and Look and references line of
the brief is an item, and so is each `in the slice` and `thin stand-in` line of Your systems (a
stand-in passes when it is there and works at its simplest; a `later` one is not an item). Give
each an id (F1, M1, C1, L1, S1...) and judge it: `pass`, `missing`, `broken` or
`not_assessed`, with its evidence: a shot on disk that shows it, or the place in the code that
builds it (`main.gd:214`). `pass` is "it is there and does what the line says", never "it feels
right". An item no shot or line of code can show (a sound, a feel line) is `not_assessed` with
its why, never a pass.

## 5. Record

Write `<p>/evidence/check.md`: the date, each row of section 1 with `pass`, `fail` or `not
assessed: <why>`, the commands run, the shot paths, and the checklist, one line an item. Then
mark the brief's Features: `[x]` for each item that passed, `[ ]` for the rest. Go on to Phase 6.
