# /prototype — Phase 6: Handover and Playtest Debrief

> Part of `/prototype`. `SKILL.md` names when to read this file; the settings it
> resolved and the rules under its later headings still apply here.

**In this file:** 1 The handover card · 2 Commit and tag · 3 Play it, then the debrief · 4
Changes and reactions

## 1. The handover card

**Engine path.** Hand over in one reply: the play screenshot, then the card as this text block,
line for line, with each line's name as written, then the commit question (section 2) as the
last thing. Anything more goes below the card, never in its place.

```text
How to play: <controls>
Open: godot --path prototypes/<name>   (or open prototypes/<name>/project.godot in the editor and press F5)
Question: <the brief's Question line>
Check: parse <pass|fail> · runs <pass|fail|headless only> · shot <pass|not assessed (why)>
Brief checklist: <passed> of <items> pass
  fail <id> <the item's first words>: missing | broken
  not assessed <id> <the item's first words>: <why>
Fixed: <each fix the check made: what changed>
Not as you said: <a brief word missed>: <why>
Still broken: <what>
Guessed: <what the build decided that the brief did not say>
References: <file> for <what it set>; <sound or link> (note only: not heard | not watched)
Not yet played by a person.
```

The Brief checklist shows every item that is not a pass, one a line; with all passed, the one
line alone. Leave out Fixed, Not as you said, Still broken, Guessed and References when they are
empty. A row that could not run is named *not assessed* with why, never passed. "Not yet played
by a person" stays on every card until the person has played it: nothing you ran judges whether
it is fun.

When the brief names a reference game and the goal is `sell`, `early_access` or `publisher`, add
one line under the card: the reference's name, art and logos cannot ship. Say it once.

**Paper path.** No card: name the two files and go on to section 3.

## 2. Commit and tag

The first build is the point every later change can go back to. Run `git rev-parse
--is-inside-work-tree` to see whether the project has git. Ask with the question tool: "Commit
this prototype and tag it `prototype/<name>`, so any later change can be undone back to it?"
Options: Commit and tag / Not now. With no git, the first option is "Start git here, commit and
tag". When `bash .claude/scripts/ship-pr.sh check` prints `ok`, add "Commit and tag on a new branch
+ pull request" (branch `proto/<name>`), as `.claude/docs/commit-and-pr.md` describes: steps 2-4
below run between `ship-pr.sh branch` and `ship-pr.sh open`.

On an explicit yes only:

1. With no git: `git init`.
2. `git add -- prototypes/<name> prototypes/.gdignore design/game-brief.md` (the brief when this
   run wrote or marked it).
3. `git commit -m "feat: prototype <name>" -m "Brief: design/game-brief.md" -- <the paths
   added>`: only those paths go in, whatever else is staged.
4. `git tag prototype/<name>`.

Then say in one line what happened ("Tagged prototype/<name>", "Not committed", or the step that
failed and what it printed), and go on to section 3 in the same reply.

## 3. Play it, then the debrief

Say:
> "The prototype is ready. Run `godot --path prototypes/<name>` (or open it in the Godot editor
> and press F5) and play it a few times, as a player, not the developer. Come back here when you
> have a feel for it."

For the paper path:
> "Read through `prototypes/<name>/rules.md` and walk through the `play-log.md` as if you're
> playing it for the first time. If you have someone nearby, try running the rules with them.
> Come back when you've seen at least one full play cycle."

**If nobody can play it this session**, do not ask for a verdict and do not infer one from how
the build looks: the recommendation is **NOT ASSESSED — built, not played**. Write the report
with that verdict (Phase 7, asking first) and name the next step: play it, then say "I've played
it" to `/prototype`, which runs this debrief.

Once the user returns, ask these questions **one at a time** — wait for each answer before
asking the next:

1. **Hypothesis check:**
   > "The hypothesis was: [the brief's Question line]. Did it hold up — CONFIRMED, PARTIALLY
   > CONFIRMED, or REFUTED? Tell me what you saw."

2. **Best moment:**
   > "What was the moment — if any — where it felt like it was working? Be specific."

3. **Worst moment:**
   > "What was the most frustrating, confusing, or broken moment? Be specific —
   > not 'it felt slow' but 'the jump took about half a second to respond and it
   > felt like I was fighting the controls'."

4. **Surprise:**
   > "Did anything happen that you didn't expect — good or bad?"

5. **Verdict:**
   > "PROCEED, PIVOT, or KILL — and one sentence why."

Collect all answers before moving to report generation. If any answer is vague ("it felt
fine"), ask one follow-up: "Can you be more specific? What exactly felt fine about it?"

Their best moment, and anything else they say they love, become Keep lines in the brief, in
their words; what they say after play goes on In your words as `After play:` lines. Write them
and say so in one line.

## 4. Changes and reactions

**A change they ask for**, during the debrief or after it ("make the jump higher", "slower
enemies"): name the one or two places it touches in one line, make it in
`prototypes/<name>/`, then run the check's parse, runs and shot rows again
(`references/5b-check.md` section 2) and show the new shot. A change that would undo a Keep line
asks first. Then the debrief goes on where it was. Each change is one commit when they said
yes to commits (`fix:` or `feat: prototype <name>: <the change>`).

**They love it:** a Keep line, and the debrief goes on. **They hate it:** it is still the
prototype they have: offer to fix what put them off (recommended), pivot or kill, and ask what
put them off most when they have not said. A fix is a change, above.

A change never grows the prototype past its question: a new system or a second level is a
PIVOT or a PROCEED, not a change.
