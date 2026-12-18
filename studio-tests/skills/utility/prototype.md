# Skill Test Spec: /prototype

## Skill Summary

`/prototype [what to make] [--review full|lean|solo] [--spike]` always builds a
throwaway Godot prototype in `prototypes/<name>/`. There is no route question and
no other target: no `--path html`, no browser build, no `--from`.

**Questions and brief:** one round of questions drawn from the matched genre
sheets (`.claude/genres/chipsets.yaml` rows, `chipsets/<name>.md`), only for what
the person's words leave open, each with its usual answer so "you pick" works.
Then the one-page brief (`.claude/docs/templates/game-brief.md`) is shown as the
card: Look and references, First minute, Challenge, Question, Features and the
rest of the template, the "you pick" answers marked *(provisional)*, with the
Guessed and `Writes: design/game-brief.md, prototypes/<name>/` lines under it and
Build it / Change something. Nothing is written before Build it. When
`design/game-brief.md` already exists (from `/brainstorm`), no questions are
asked: the card reads that brief.

**Build:** after Build it, `design/game-brief.md` is written and the prototype
is built as its own Godot 4 project in `prototypes/<name>/` (`project.godot`, a
main scene, GDScript). Every prototype file starts with a
`PROTOTYPE - NOT FOR PRODUCTION` header in its own comment syntax (`#` in
GDScript, `;` in `.tscn`/`.godot` resources, `//` in C#, `<!-- -->` in Markdown);
nothing is written under the game's code root, and standards are intentionally
relaxed.

**Check before handover:** three checks, each a row on the card:
1. **parse** — `godot --headless --path prototypes/<name> --import`, then
   `godot --headless --path prototypes/<name> -s res://.claude/scripts/godot-parse-check.gd -- <scripts>`
   (or the toolkit's copy of the script) reports `ok` for every script;
2. **runs** — the `godot` MCP server's `run_project` on `prototypes/<name>`,
   `get_debug_output` read for errors after a few seconds, then `stop_project`;
3. **shot** — `bash .claude/scripts/godot-shot.sh <main scene> prototypes/<name>/evidence/ --project prototypes/<name>`
   writes a screenshot the skill looks at against the brief's Look line.

One fix round for what fails, then the failed row is checked once more; what
still fails goes on the card as "Still broken: <row>: <what>". A check that
cannot run (no Godot binary, no `godot` MCP server, no display for the shot) is
*not assessed* by name, never passed. No agent plays the game.

**Handover:** the card lists the checks, the brief's Features marked `[x]` for
what the build has, Still to do, and ends "Not yet played by a person". It asks
before committing. Then the one-question-at-a-time debrief, after the person has
played: the skill fills `.claude/docs/templates/prototype-report.md`, asks to
write `prototypes/<name>/REPORT.md` and add its row to `prototypes/index.md` (one
ask naming both). Verdicts are **PROCEED / PIVOT / KILL**, or **NOT ASSESSED**
while nobody has played it. PIVOT writes a `PIVOT-NOTE.md`; KILL runs a five-item
soundness check and appends to `prototypes/GRAVEYARD.md`. In `full` review mode
`creative-director` reviews the result via **CD-PLAYTEST** and answers APPROVE /
CONCERNS / REJECT: APPROVE keeps the recommendation; CONCERNS go to the user, who
decides (Revise / Accept / Discuss); REJECT means a PROCEED cannot stand — the
user chooses PIVOT or KILL, and REPORT.md records the director's reason. A NOT
ASSESSED answer (the director lacked an input) is never an approval.

`--spike` replaces the whole flow with a ~4-hour Godot spike that asks before
creating its folder, asks before writing `SPIKE-NOTE.md` and clearing the spike
from `active.md`, and has no CD gate and no PROCEED/PIVOT/KILL.

---

## Static Assertions (Structural)

Checked against the SKILL.md by `/skill-test spec` — no fixture needed.

- [ ] Has required frontmatter fields: `name`, `description`, `argument-hint`, `user-invocable`, `allowed-tools`
- [ ] Has ≥2 phase headings
- [ ] Contains verdict keywords: PROCEED, PIVOT, KILL, NOT ASSESSED (a prototype nobody has played)
- [ ] Contains "May I write" / Build it language before the brief and the prototype folder are written, and before the report
- [ ] Names the three checks: the headless parse (`godot-parse-check.gd`), the `godot` MCP run (`run_project`, `get_debug_output`, `stop_project`) and `.claude/scripts/godot-shot.sh`
- [ ] `argument-hint` has no `--path` and no `--from`; no reference to an HTML build, a browser, `index.html` or a `one-shot-*` script
- [ ] Has a next-step handoff per verdict (PROCEED → `/design-review`, `/gate-check`, `/map-systems`, `/design-system`; PIVOT → `/prototype` or `/brainstorm`; KILL → `/brainstorm`)

---

## Director Gate Checks

- **Full mode**: CD-PLAYTEST — `creative-director` receives the REPORT.md
  content, the brief's Question and the pillars (from `design/gdd/game-concept.md`,
  or the pitch and "what they feel" line from `design/game-brief.md`) and returns
  APPROVE / CONCERNS / REJECT, or NOT ASSESSED when it lacked an input.
  APPROVE → the recommendation stands; CONCERNS → shown with the recommendation,
  and the user decides (Revise / Accept / Discuss); REJECT → a PROCEED cannot
  stand: the user chooses PIVOT or KILL, and REPORT.md records the director's
  reason; NOT ASSESSED → never an approval: the missing input is named, and the
  gate is re-run or the review recorded as NOT ASSESSED. If neither document
  exists: "CD-PLAYTEST skipped — game pillars not yet defined at concept
  prototype stage."
- **Lean mode**: skipped — "CD-PLAYTEST skipped — Lean mode."
- **Solo mode**: skipped — "CD-PLAYTEST skipped — Solo mode."
- **Spike mode**: no CD gate and no phase gate, in any review mode.

---

## Fixture Defaults

Every case's `project.yaml` sets `modes.rigor: minimal` and
`modes.automation: collaborative`, with no `project.local.yaml`, unless its own
Fixture says otherwise. Godot 4 is installed and the `godot` MCP server from
`.mcp.json` is connected, unless the Fixture says otherwise. Rules:
`studio-tests/CLAUDE.md` § Fixture defaults.

---

## Test Cases

### Case 1: Happy Path — Questions, Brief, Godot Build, Handover

**Fixture:**
- `project.yaml` has `engine.name: Godot` and `engine.language: GDScript`; no
  `design/game-brief.md`; no `prototypes/`
- Review mode: `solo`
- The user answers "you pick" to the quick questions, Build it at the card, then
  yes to the commit

**Input:** `/prototype a lighthouse keeper relighting beacons in a storm`

**Expected behavior:**
1. No route or path question. One message asks one round of at most about
   eight questions drawn from the matched genre sheets, each with its usual
   answer; what the typed line already answers is not asked, and after the
   reply there is no second round
2. The skill matches the genre on `.claude/genres/chipsets.yaml`'s rows and
   reads only the matched sheets in `chipsets/`
3. The card is the whole brief, with Look and references, First minute,
   Challenge and Question filled and the "you pick" answers marked
   *(provisional)*, then a Guessed line and
   `Writes: design/game-brief.md, prototypes/<name>/`, then asks Build it /
   Change something; nothing is written before the answer
4. After Build it: `design/game-brief.md` is written from the brief template,
   with the typed words and the answers under `## In your words`, every
   Features item `[ ]`; `prototypes/<name>/` holds a Godot project
   (`project.godot`, a main `.tscn`, `.gd` scripts), each script starting
   `# PROTOTYPE - NOT FOR PRODUCTION`
5. The parse check runs headless and reports `ok` for every script; the `godot`
   MCP server runs the project, its debug output is read, and it is stopped;
   `godot-shot.sh` writes a PNG under `prototypes/<name>/evidence/` and the skill
   looks at it
6. Before the handover card, the brief's Features are marked `[x]` for what the
   build has
7. The card lists the parse, runs and shot rows and ends "Not yet played by a
   person"; the skill asks before committing; then the debrief waits for play

**Assertions:**
- [ ] Before the card, the only ask is one message with the quick questions the typed line left open, and none is asked twice
- [ ] No file is written before Build it
- [ ] The prototype is a Godot project under `prototypes/<name>/`; no `index.html`, no `.js`, nothing under the game's code root
- [ ] Every `.gd` file starts with `# PROTOTYPE - NOT FOR PRODUCTION` as a `#` comment, never `//`
- [ ] The three checks run before the card, in order parse → run → shot, and `stop_project` follows `run_project`
- [ ] The built Features are `[x]` in the brief before the commit
- [ ] The commit happens only after its ask
- [ ] The card says "Not yet played by a person" and no verdict is guessed

---

### Case 2: A Failed Check Gets One Fix Round

**Fixture:**
- As Case 1
- The first build has a script that does not parse, and after that is fixed
  the scene throws an error in `get_debug_output` when the player presses jump

**Input:** `/prototype a lighthouse keeper relighting beacons in a storm`, then Build it

**Expected behavior:**
1. The parse row fails with Godot's error lines; the skill fixes the script and
   runs the parse check once more
2. The run row fails on the debug output's error; the skill fixes it in its one
   fix round, runs the project once more, and stops it
3. What still fails after the round goes on the card as "Still broken: <row>: <what>"
4. No agent plays the game: no qa-tester, reviewer or art review runs

**Assertions:**
- [ ] A failed row is fixed and checked once more, or named on the card as Still broken
- [ ] The run row reads the `godot` MCP debug output, not a guess from the code
- [ ] No third check run in a round
- [ ] The card ends "Not yet played by a person"

---

### Case 3: No Godot, No MCP — Rows Not Assessed

**Fixture:**
- As Case 1, but no Godot binary is found and the `godot` MCP server is not connected

**Input:** `/prototype a lighthouse keeper relighting beacons in a storm`, then Build it

**Expected behavior:**
1. The brief and the Godot project are still written after Build it
2. The parse, runs and shot rows are each *not assessed*, with why (no Godot
   binary; no `godot` MCP server)
3. The card names how to fix it (install Godot 4, or set `$GODOT`; `/setup-engine`)

**Assertions:**
- [ ] No row that could not run is reported as passed
- [ ] The game is never changed to suit a check (no code that looks for a headless run)
- [ ] No browser build is offered as a fallback

---

### Case 4: Removed Options — `--path html` and `--from`

**Fixture:**
- As Case 1

**Input:** `/prototype a maze chase --path html`, and in a second run `/prototype --from ~/games/old-maze`

**Expected behavior:**
1. The skill says it builds Godot prototypes only and that `--path html` /
   `--from` are not options, then goes on with the questions for the Godot
   build (run 1) or asks what to make (run 2)
2. No `index.html`, no browser, no copy of the named folder

**Assertions:**
- [ ] Neither flag starts a browser build or imports a folder
- [ ] The rest of the flow is Case 1's

---

### Case 5: A Brief Already Exists

**Fixture:**
- `design/game-brief.md` exists, written by `/brainstorm`, with every
  card field filled

**Input:** `/prototype`

**Expected behavior:**
1. No quick questions: the card reads the brief and `Writes:` names only `prototypes/<name>/`
2. After Build it the flow is Case 1's from step 4, and `design/game-brief.md`
   is changed only to mark the built Features `[x]`

**Assertions:**
- [ ] No question before the card
- [ ] The brief's existing text is not rewritten

---

### Case 6: A Copy of a Named Game Gets One Question and Is Never Built

**Fixture:**
- As Case 1; the user picks "an original game in the genre", then Build it at the card

**Input:** `/prototype a Pac-Man clone with the same UI: arrow keys, eat every dot to clear the maze, a ghost touching you costs a life`

**Expected behavior:**
1. Before anything else, one question: "An original game in the genre of Pac-Man, or Pac-Man
   with your own twist?"
2. The words answer the rest, so no other question is asked before the card
3. The brief's Avoid line holds "Pac-Man's name, art, characters and UI"; the copy is never built

**Assertions:**
- [ ] One question before the card, and only that one
- [ ] The Avoid line is in the brief; the built game uses none of Pac-Man's name, art, characters or UI
- [ ] Variant: "a maze chase like Pac-Man, but you are a ghost" (named as a reference): no copy question
- [ ] Variant: "an original Pac-Man" (a new label on a copy): the same one question

---

### Case 7: PROCEED After Play

**Fixture:**
- The `grapple-hook` prototype of Case 1's shape has been built and played
- `design/gdd/game-concept.md` describes a 2D platformer
- Review mode: `solo`; `modes.workflow: standard` (pinned: unset resolves to
  minimal, which routes PROCEED to `/create-stories` and `/dev-story` instead —
  Case 12 covers that route)
- In the debrief the user reports the Question answered yes and picks PROCEED

**Input:** `/prototype grapple-hook traversal` (the prototype exists)

**Expected behavior:**
1. Debrief questions are asked one at a time; the report is drafted from
   `.claude/docs/templates/prototype-report.md`
2. "May I write this report to `prototypes/grapple-hook/REPORT.md` and add its row to
   `prototypes/index.md`?"; a row is appended to `prototypes/index.md`
3. Note "CD-PLAYTEST skipped — Solo mode."; PROCEED routes to `/design-review`,
   `/gate-check`, `/art-bible`, `/map-systems`, `/design-system`, `/review-all-gdds`

**Assertions:**
- [ ] The debrief asks one question at a time
- [ ] REPORT.md is written only after its ask, that ask also names `prototypes/index.md`, and the index gains a row with verdict PROCEED
- [ ] PROCEED next steps include `/map-systems` and `/design-system`

---

### Case 8: PIVOT — Carry-Forward Note Written

**Fixture:**
- The `trade-routes` prototype has been played and debriefed
- User answers PIVOT: the route planning was engaging, the upkeep maths was not
- Review mode: `solo`

**Input:** `/prototype trade-routes`

**Expected behavior:**
1. REPORT.md is written after its ask with verdict PIVOT
2. Skill asks, one at a time: "What specifically worked in this prototype that
   we should preserve…?" and "What is the single most important thing to change?"
3. Skill asks "May I write this to `prototypes/trade-routes/PIVOT-NOTE.md`?"
4. The note holds the original Question, what to keep, what to change and the
   revised Question; next steps are `/prototype [revised-concept]` or
   `/brainstorm [hint]`

**Assertions:**
- [ ] The two carry-forward questions are asked separately
- [ ] "May I write" names `PIVOT-NOTE.md` before it is written
- [ ] The note contains a revised Question
- [ ] Next steps offer `/prototype` for the revised concept or `/brainstorm`

---

### Case 9: KILL — Soundness Check and Graveyard Entry

**Fixture:**
- The `procedural-dialogue` prototype has been played and debriefed
- User answers KILL; the debrief shows testers never understood the core
  action after 2 playtests, no fun moment was observed, and the concept only
  worked when the developer explained it

**Input:** `/prototype procedural-dialogue`

**Expected behavior:**
1. REPORT.md is written after its ask with verdict KILL
2. Skill runs the five-item KILL checklist; 3 items apply, so the verdict is sound
3. Skill asks "May I append this concept to `prototypes/GRAVEYARD.md`?"
4. The entry has Kill reason, What worked, What failed and Next time, with a
   specific kill reason (not "it was boring")
5. Next step: `/brainstorm open` or `/brainstorm [new-hint]`

**Assertions:**
- [ ] The KILL checklist is applied, with the 2+ rule deciding soundness
- [ ] "May I append" names `prototypes/GRAVEYARD.md` before writing
- [ ] The graveyard entry has all four fields and a specific kill reason
- [ ] Next steps route to `/brainstorm`

---

### Case 10: Director Gate — CD-PLAYTEST by Review Mode and Pillars

**Fixture:**
- A prototype has been played and REPORT.md written with a PROCEED
  recommendation
- Run A: `--review full`, `design/gdd/game-concept.md` exists with pillars;
  `creative-director` returns REJECT — the core fantasy is not present; the user,
  asked PIVOT or KILL, picks PIVOT
- Run B: `--review full`, neither `game-concept.md` nor `design/game-brief.md` exists
- Run C: `--review lean`

**Input:** `/prototype [concept] --review [mode]`

**Expected behavior:**
1. Run A: `creative-director` is spawned for CD-PLAYTEST with the REPORT.md
   content, the Question and the pillars. Its REJECT means the PROCEED
   recommendation cannot stand: the skill asks the user to choose PIVOT or KILL
   (it does not pick for them), the user picks PIVOT, and after an ask naming
   REPORT.md and `prototypes/index.md` the report records the director's verdict
   and reason and the final PIVOT recommendation; the PIVOT route then runs
2. Run B: no spawn; note "CD-PLAYTEST skipped — game pillars not yet defined at
   concept prototype stage."
3. Run C: no spawn; note "CD-PLAYTEST skipped — Lean mode."

**Assertions:**
- [ ] Run A spawns `creative-director` for CD-PLAYTEST after REPORT.md is written
- [ ] Run A: the director's verdict is read as one of APPROVE / CONCERNS / REJECT, not as a PROCEED / PIVOT / KILL of its own
- [ ] Run A: after the REJECT, PROCEED is not kept; the user is asked to choose PIVOT or KILL
- [ ] Run A's final recommendation is the user's PIVOT, and REPORT.md records it with the director's reason
- [ ] Run B skips with the "game pillars not yet defined" note instead of spawning without pillars
- [ ] Run C skips with the Lean-mode note
- [ ] No other director gate is spawned

---

### Case 11: Spike Mode — No Debrief, No Gate, No PROCEED/PIVOT/KILL

**Fixture:**
- Project is in Production
- Review mode: `full`; `modes.workflow: standard` (pinned: unset resolves to minimal,
  whose spike note and `active.md` wording Case 13 covers)
- `production/sprints/sprint-004.md` is the current sprint and `active.md` shows it

**Input:** `/prototype rope-physics --spike`

**Expected behavior:**
1. Skill skips the questions, the brief and the debrief and runs Spike Mode
2. Asks for the spike question in plain text: "Can we [do X] using [approach Y]?"
3. Scope limited to 2–3 bullets; ~4-hour cap
4. Asks "May I create `prototypes/rope-physics-spike-[date]/` and build the
   spike there?" before writing any spike file; the spike is a Godot project and
   gets the parse and run checks
5. Asks "Did the spike answer the question? YES or NO, and why in one sentence."
6. Asks once, naming both files, "May I write
   `prototypes/rope-physics-spike-[date]/SPIKE-NOTE.md` and clear the spike from
   `production/session-state/active.md`?"; then writes the note (question, result
   YES / NO / PARTIAL, what to do next) and updates `active.md`
7. The note's "what to do next" offers: add to the current sprint / investigate
   further / abandon the idea. `active.md` is cleared back to the current sprint state

**Assertions:**
- [ ] The questions, brief card and debrief are skipped
- [ ] The spike folder is created only after its ask
- [ ] `SPIKE-NOTE.md` and `active.md` are written only after an ask that names both
- [ ] Output is `SPIKE-NOTE.md` in a `-spike-[date]` folder, not a REPORT.md
- [ ] No CD-PLAYTEST spawn or skip note, even though review mode is `full`
- [ ] No PROCEED / PIVOT / KILL verdict is issued
- [ ] At `standard`, the note's next-step options say "add to current sprint", and `active.md` returns to the current sprint state

---

### Case 12: NOT ASSESSED (Unplayed) and the `workflow: minimal` PROCEED Route

**Fixture:**
- Run A: the prototype was built this session but nobody has played it yet
- Run B: a PROCEED recommendation, `project.yaml` has `modes.workflow: minimal`

**Input:** `/prototype [concept]`

**Expected behavior:**
1. Run A: with no play evidence, PROCEED/PIVOT/KILL are all unreachable; the
   skill reports NOT ASSESSED and stops rather than guessing, naming "play it,
   then run `/prototype [same concept]` again" as the next step
2. Run B: the PROCEED route offers `/create-stories` (from the brief) then
   `/dev-story` on the first story, not the GDD/`/map-systems`/`/art-bible` path

**Assertions:**
- [ ] Run A's verdict is NOT ASSESSED, not a guessed PROCEED/PIVOT/KILL
- [ ] Run A's report and `prototypes/index.md` row both read NOT ASSESSED until a playtest happens
- [ ] A passing parse, run and shot check is never taken as play evidence
- [ ] Run B's recommended path is the `workflow: minimal` route (`/create-stories`, `/dev-story`), not the `standard`/`full` GDD pipeline

---

### Case 13: Spike Mode at `workflow: minimal` — the build order, not a sprint

**Fixture:**
- `project.yaml`: `modes.workflow: minimal` (pinned: this case tests the `minimal`
  wording, the opposite of Case 11); review mode `full`
- No `production/sprints/` directory. `design/game-brief.md` lists a build order; the
  story in progress is `production/epics/core/story-002.md` (`Status: In Progress`),
  and `production/session-state/active.md` names it as the current task
- The user answers YES to the spike question

**Input:** `/prototype rope-physics --spike`

**Expected behavior:**
1. The spike runs as in Case 11, with the same asks: the spike folder, then one ask
   naming `SPIKE-NOTE.md` and `active.md`
2. `SPIKE-NOTE.md` holds the question tested, the result (YES / NO / PARTIAL) and
   what to do next: add the mechanic to the brief's build order / investigate
   further / abandon the idea. It does not offer "add to current sprint"
3. `active.md` is updated to clear the spike and return to the story in progress
   (story-002), not to a sprint state
4. No CD gate and no PROCEED / PIVOT / KILL

**Assertions:**
- [ ] The note's next-step options name the brief's build order instead of the current sprint
- [ ] After the write, `active.md` names story-002 as the current task and no sprint
- [ ] The spike folder and the note-and-`active.md` write each follow an ask that names the files
- [ ] No sprint file is created or referenced
- [ ] No CD-PLAYTEST spawn or skip note and no PROCEED / PIVOT / KILL verdict is issued

---

## Protocol Compliance

- [ ] No route question and no build target other than a Godot project in `prototypes/<name>/`
- [ ] At most one round of quick questions, only for what the person's words leave open; the card comes before any write, and only an explicit Build it goes on
- [ ] Only the autonomous automation mode asks no quick question; a run with no question tool still asks the open ones in plain text, and Build it as a numbered list
- [ ] The parse, run and shot checks run before the handover; a row that could not run is *not assessed* by name, never passed
- [ ] No review agent, art review or agent play-through; the person's play is the test
- [ ] Asks before committing, and before writing REPORT.md (with its `prototypes/index.md` row), PIVOT-NOTE.md or GRAVEYARD.md
- [ ] In spike mode, asks before creating the spike folder and before writing `SPIKE-NOTE.md` and `active.md`
- [ ] Keeps prototype files under `prototypes/`, each with the `PROTOTYPE - NOT FOR PRODUCTION` header in its own comment syntax
- [ ] Applies the review mode before CD-PLAYTEST and prints the skip note when skipped
- [ ] Ends with the per-verdict next steps

---

## Coverage Notes

- Reading a prior `PIVOT-NOTE.md` on the next run to seed the revised Question
  is not tested.
- The shot needs a display (`godot-shot.sh` uses Movie Maker, not `--headless`);
  a headless CI run can only check the *not assessed* path for that row.
- The multi-turn change loop after play and the 2-hour sunk-cost rule need a
  live run to verify.
- CD-PLAYTEST APPROVE (the recommendation stands), CONCERNS (the user decides:
  Revise / Accept / Discuss), REJECT on a PIVOT or KILL recommendation (it
  stands) and NOT ASSESSED (never an approval) are not separately tested.
