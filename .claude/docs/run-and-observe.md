# Run and Observe

Shared procedure for any skill that closes a story which changes something a
player can see. Used by `/dev-story` (Phase 6) and `/story-done` (Phase 3), and
by `/prototype`'s check before handover. **A parse check is not a run, and a
story nobody looked at does not close.** This file explains how to look.

`.claude/docs/coding-standards.md` is the authority for *what* evidence a story
needs. This file is the procedure for *producing* it.

## The rule

Every story that changes something player-observable is **launched and observed
before it closes**, and the observation is a **retained screenshot** in
`production/qa/evidence/`. Compiling proves the code loads. Tests prove the
logic. Neither proves the text fits in the box.

The agent can see images: Claude Code's `Read` tool renders a PNG. Godot gives
three unattended ways to look, each answering a different question:

| Tool | Answers | Renders |
|---|---|---|
| `godot --headless` (parse check, short run) | Does it load and run without script errors? | No |
| The `godot` MCP server (`run_project`, `get_debug_output`, `stop_project`) | What does the windowed run print: errors, warnings, the game's own `print`s? | Yes, no picture |
| `.claude/scripts/godot-shot.sh` | What is on screen at frame N? | Yes, PNGs |

The MCP server (Coding-Solo/godot-mcp, written into the game's `.mcp.json` by
`setup/link.sh`) takes no screenshot; `godot-shot.sh` does. Use all three for a
visible change.

## The procedure

1. **Parse.** After `godot --headless --path . --import` (it builds the class
   cache `class_name` needs), check every changed script:

   ```
   godot --headless --path . -s res://.claude/scripts/godot-parse-check.gd -- res://src/a.gd res://src/b.gd
   ```

   It prints `ok: <path>` or `PARSE FAIL: <path>` with Godot's error above it,
   and exits 1 on any failure. In a project whose `res://` does not hold
   `.claude/` (a prototype in `prototypes/<name>/`), give the script's absolute
   path after `-s`.
2. **Run for errors.** `run_project` on the `godot` server, with the project's
   absolute path and the scene the story touched; wait a few seconds (do what the
   scene needs to reach its state); `get_debug_output`; `stop_project`. Every
   `SCRIPT ERROR`, `ERROR:` and `WARNING:` line in the output is read; an error is
   a defect. With the server not connected, run `godot --headless --path .
   --quit-after 300 <scene>` instead and say so: a headless run does not render,
   so shader and rendering errors stay unseen.
3. **Launch straight into the scene the story touched.** A feature that is only
   reachable through the main menu and three clicks is a feature the run will not
   reach. Stories should be written so their surface is reachable from a scene
   path (see Reaching the state).
4. **Capture:**

   ```
   mkdir -p production/qa/evidence/[story-slug]
   bash .claude/scripts/godot-shot.sh res://scenes/shop.tscn production/qa/evidence/[story-slug] --at 60
   ```

   It runs the scene in a window at a fixed frame rate with Godot's Movie Maker
   and keeps the frames asked for, as `shot-00060.png` (`--at 30,90,150` for
   several; `--all` for a sequence; `--size 1920x1080` for another window). It
   prints one `shot` row per file and a `log` row for Godot's output, which
   holds that run's errors too. It removes the folder's earlier `shot-*.png`, so
   give each state its own folder. It needs a display and refuses `--headless`:
   Movie Maker renders. Exit 1: no Godot or no `project.godot`; 3: Godot ran and
   wrote no frame (read the log).
5. **Look.** `Read` each PNG. Compare what is on screen to the acceptance
   criteria. Clipped text, an overflowing panel, a missing element, the wrong
   colour, a grey void where the scene should be — these are defects, and this is
   the only step that finds them.
6. **Retain.** The shots are already in the story's evidence folder.
   `[story-slug]` is the story file's name without `.md`: `story-003-light-pickup`
   for `production/epics/core/story-003-light-pickup.md`. Reference the image from
   the evidence doc. A screenshot that was taken and discarded is an assertion,
   not evidence. Beside it, stamp the files it proves:
   `bash .claude/scripts/review-receipts.sh hash <each file the story changed> > production/qa/evidence/[story-slug]/stamp.txt`.
   A later edit to one of them then shows the evidence as older than the code.
7. **Report** one `Run result:` line in the implementation summary — vocabulary
   below.

**Frame size.** Movie Maker records at the project's viewport size
(`display/window/size/viewport_width` and `_height`, 1152x648 when unset); `--size`
only sizes the window. The log's `recording movie in <W>×<H>` line says which.

**Capture-on-trigger alternative**, for a state a scene launch cannot reach: an
autoload that on the wanted condition does `await RenderingServer.frame_post_draw`,
then `get_viewport().get_texture().get_image().save_png(path)`, then
`get_tree().quit()`. It saves at the window size.

### Finding Godot

`godot` is not always on the `PATH` (on macOS it is inside the `.app`, on Windows
wherever it was unzipped). `bash .claude/scripts/godot-bin.sh` prints the binary
it finds (`$GODOT`, `$GODOT_PATH`, the `PATH`, then where `setup/install-tools.sh` installs it on
macOS, Linux and Windows),
and `godot-shot.sh` and `setup/link.sh` (for `.mcp.json`) use it. `engine.path` in `project.yaml`, when
set, is where the editor lives. Absence from the `PATH` is not absence of Godot:
resolve it before concluding "no engine on this machine".

### No display

Linux CI with no display needs `xvfb-run` in front of `godot-shot.sh`;
`--headless` is not a substitute.

### Inside Claude Code's sandbox (Linux, WSL2)

With Claude Code's sandbox on, a shell command on Linux or WSL2 cannot open a
Unix socket, and a game window needs one to reach the screen. Godot stops with
`Unable to create DisplayServer, all display drivers failed`. That is the
sandbox, not the game. Run that one launch again outside the sandbox (the Bash
tool's `dangerouslyDisableSandbox`). Claude Code asks you first, as for any
command outside the sandbox; everything else stays inside it. Refused, or turned
off with `allowUnsandboxedCommands: false`:
`Run result: NOT VERIFIED — the sandbox refused the game's window`.

## The `Run result:` line

Exactly one of three shapes, in the implementation summary:

- **`Run result: OBSERVED — <what was on screen, one line>`** with the retained
  path. *"Shop panel renders, all 6 slots inside the frame, prices legible at
  720p, no errors in the debug output —
  `production/qa/evidence/shop-panel/shot-00060.png`."*
- **`Run result: NOT VERIFIED — <reason>`**. Godot not found, no display, the
  run crashed, the screenshot empty or black. This is a **blocker** at the
  default gate level for Visual/Feel and UI stories, not a note — a story nobody
  looked at does not close. Under an explicit `testing.strict.visual`/`.ui:
  false` it is recorded and the story may close with the gap in
  `## Completion Notes`. A run whose errors were read but whose screen was not
  (the MCP server only, or headless only) is NOT VERIFIED for the look, and says
  which half it covered.
- **`Run result: N/A — <reason>`**, only for a story with genuinely nothing
  observable — a pure data migration, a save-format change with no surface.
  Say why. "It's a Logic story" is not a reason: a damage formula has a number
  on screen somewhere.

The run is **not waived at `qa.level: minimal`**. Tests are waived there; the
look is not. It is the cheapest verification in the pipeline and the one
whose absence produces a well-tested game that looks wrong.

## What a still can and cannot show

**Can:** layout, clipping, overflow, presence, alignment, colour, legibility,
that the right screen appeared at all. This is where shipped visual defects
actually live.

**Cannot:** timing, responsiveness, weight, animation curves, audio sync — the
"feel" half of Visual/Feel. `godot-shot.sh --all` gives a frame sequence, which
shows motion frame by frame but not how it feels in the hands. Feel stays a human
check in `/team-qa`. Say which half the screenshot covered.

## Reaching the state

A screenshot of the title screen verifies nothing about depth 2. Either launch
the scene directly (any `.tscn` is a valid scene argument), or write a small
`res://debug/shot_<state>.tscn` that instances the scene and sets the state
(`gold = 500`, `depth = 2`) in its `_ready()`. Write stories so their surface is
reachable one of those ways; a story that is not is a story that will be marked
`NOT VERIFIED` every time.

---

*Commands above were run on macOS and Windows with Godot 4.7.2 (gdUnit4 6.2.2).
`docs/engine-reference/godot/` is the project's pinned authority; check it before
trusting a version-qualified claim here.*
