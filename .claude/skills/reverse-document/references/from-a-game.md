# /reverse-document — brief: from a game

> Part of `/reverse-document`. `SKILL.md` names when to read this file; the settings it
> resolved and the rules under its later headings still apply here.

Reads a Godot game someone already made (a folder with `project.godot`) and writes its brief,
the 1.3.0 one-page shape (`.claude/docs/templates/game-brief.md`), with the Features it has
marked built, so the next story is new work and never a rebuild. It says what it could not read,
by name, instead of guessing. Run as `/reverse-document brief <folder>`.

**In this file:** 1 Read what is there · 2 Enough to go on? · 3 Read the code · 4 Look at it ·
5 The brief · 6 The record · 7 Show it and write

## 1. Read what is there

Read `project.godot` by section: `config/name` (the title), `run/main_scene`, the `[input]`
actions and their events, `[autoload]`, the renderer and the enabled plugins. Then Glob the
folder for `*.gd`, `*.cs`, `*.tscn`, `*.tres`, `*.gdshader`, the audio files and `addons/`
(skipped: an addon is not the game), and note each script's length. Grep the scripts for
`TODO`/`FIXME`, for `randi`/`randf`/`RandomNumberGenerator`/`Time.get_` (the `count` rows: how
often each appears), for `FileAccess`/`ConfigFile`/`ResourceSaver` (saves), for
`HTTPRequest`/`MultiplayerPeer`/`WebSocketPeer` (network), and for `@export` and upper-case
`const` values (the tuning values). A README or notes file beside the game is a source too: read
it, name it, never paste it.

## 2. Enough to go on?

The skill's Phase 3b, for a game:

- **No `run/main_scene`, or it names a missing scene:** there is nothing to start. Say so: "I
  can't find the scene the game starts in, so I can only describe its files." Features stay
  empty, with why.
- **Only `.gdc` or a `.pck` and no sources:** its rules cannot be read. Features come from the
  screenshots only, each *(guessed)*, and the card says so.
- Otherwise go on.

## 3. Read the code

Search, then read by range, in this order: the main scene and its root script; the input
handling (`_input`, `_unhandled_input`, `Input.is_action_*`) (Controls); the scene changes and
state names (Core loop, Goal & fail state); win and lose conditions; the exported and constant
tuning values; sound; saves; network calls. A file too long to read whole is read by sections.
Note each range you read, and each one you did not.

**A Feature is `[x]` only with evidence:** where it lives in the code (`file:line`), and, when a
screenshot shows it, which one. Count, never judge: the `count` rows go into the record as they
are.

## 4. Look at it

Take screenshots of the main scene: `bash .claude/scripts/godot-shot.sh <main scene>
<folder>/evidence/baseline --at 30,300,900` (after 1, 10 and 30 seconds). Look at them: the
Pitch, the look in words, and what is visibly there. It needs a display and the Godot binary;
when it cannot run, say so in the record and go on from the code.

## 5. The brief

Under the title, the skill's banner, naming the game's folder and its commit when it has one. What the code cannot say is
`INTENT UNKNOWN`. Each field carries the template's marks; unmarked only when the person said it.

| Field | From |
|---|---|
| In your words | what the person wrote about the game, word for word; a README is a source, named, not pasted |
| Pitch, Genre, Hooks | the code and the screenshots *(guessed)*; *(inferred (strong))* when the title or a README says it |
| Look and references | the game's own look in words, from the screenshots *(inferred (strong))*: view, camera, shapes, palette; References: a game it plainly follows *(guessed)* |
| First minute | what the screenshots and the start state show the player seeing and doing first *(inferred (strong))* |
| Challenge | when its first lose condition can fire, and what makes it harder, from the code *(inferred (strong))*; empty with why when it has no way to lose |
| Controls | the `[input]` actions and their handlers *(inferred (strong))* |
| Question | empty: it was not built to answer one |
| Core loop, Goal & fail state | its states and their win and lose conditions |
| Features | `[x]` each thing it does, with evidence (section 3); `[ ]` only from the person's words, or a plain to-do in the game (a `TODO`, a "coming soon" button) *(inferred (strong))* |
| Keep | empty: the person says what they love. Each answer becomes a Keep line *(you said)* |
| Avoid, Out of scope | the person's words only, else empty |
| Build order | step 1: the game as it came in, all `[x]`; then the `[ ]` items |
| Games you love / don't | a game it plainly copies or follows *(guessed)* |

**Not read, said by name** (in the brief's `INTENT UNKNOWN` lines and in the record; never
guessed):

| Row | Say |
|---|---|
| no sources | its rules were not read; Features from the screenshots, *(guessed)* |
| a missing file | a scene or resource the project names that is not there; the screenshots show what that does |
| network | name the server or service it needs; that part was not played |
| `addons/` | plugins were not read as the game |
| a range not read | by line range |
| why anything is as it is | `INTENT UNKNOWN`, never written into Keep |
| how it feels, whether it is fun | not read from code: Keep comes from the person |

## 6. The record

For a game in `prototypes/<name>/`, add a `## Read from the game` section to its
`evidence/read.md` (made when missing): what was read (files and line ranges), where each `[x]`
lives and which screenshot shows it, the not-read list, the tuning values found (name, value,
`file:line`), and the `count` rows. A game outside `prototypes/` keeps the record at the end of
the brief's draft, under `Read from the game`, and nowhere else.

## 7. Show it and write

Show the brief and the record's not-read list, then ask: "Write this brief?" (`Looks right` /
`Change something`). Corrections go into the brief *(you said)*; intent is not asked one question
at a time. Writes: `prototypes/<name>/brief.md`, and `design/game-brief.md` when there is none
or this becomes the game being worked on; the record. Only after the yes.

Then name the next step in plain words: every `[ ]` item is new work. `/create-stories`
writes one story for each `[ ]` item, and none for an `[x]` one.
