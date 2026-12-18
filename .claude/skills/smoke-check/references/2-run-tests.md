# /smoke-check — Phase 2: Run Automated Tests

> Part of `/smoke-check`. `SKILL.md` names when to read this file; the settings it
> resolved and the rules under its later headings still apply here.

## Phase 2: Run Automated Tests

**In this file:**

- `commands.test` first
- gdUnit4
- Engine not configured
- Test runner not available here
- Headless smoke: parse and boot
- Live run through the godot MCP

**Run `commands.test` from `project.yaml` when it is set** — it is the
project's own test command, the one `/setup-engine` wrote and CI runs. Use the
default below only when `commands.test` is absent, and say in the
report which of the two you ran. Wrap it in a timeout (`bash .claude/scripts/with-timeout.sh 900 …`): **a
timeout (exit 124) is a gate FAILURE, never a pass** — the run never completed
and nothing was verified. The helper works on macOS, which has no `timeout`. One outcome looks like success and is not; it is named below.

**gdUnit4** — first check that `addons/gdUnit4/bin/GdUnitCmdTool.gd` exists —
the folder has a **capital U**. If it does not, report
`NOT ASSESSED — gdUnit4 not installed at addons/gdUnit4/` instead of running
anything. Then import, whether you run `commands.test` or the
default. A fresh clone has no `.godot/` class cache, and without it gdUnit4's
runner does not load; a cache that predates a new `class_name` fails valid
code with 105. The import takes seconds when nothing changed (`godot` below is
the executable Phase 1 step 3 resolved):
```bash
godot --headless --path . --import
godot --headless -s -d --remote-debug tcp://127.0.0.1:0 res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode 2>&1
```
gdUnit4's exit code gives the verdict (run on 6.1.3 and 6.2.2):
- **0** — every test passed: PASS. **But exit 0 over zero tests is not a pass:**
  gdUnit4 aborts and still exits 0, so if the output says `No test cases found`,
  the verdict is `NOT ASSESSED — no tests found`.
- **101** — every test passed but a test leaked nodes (orphans): PASS WITH
  WARNINGS, naming the orphan count from the output. Not a failure.
- **100** — a test failed: FAIL. **105** — a test script does not parse: FAIL.
- **103** — gdUnit4 refused to run headless (`--ignoreHeadlessMode` missing);
  **104** — Godot older than 4.3: `NOT ASSESSED`, with that reason.
- **1** — Godot's own error: `GdUnitCmdTool.gd` did not load (`Failed to load
  script`), so no test ran. Usually the import above was skipped; after it,
  exit 1 is a FAIL.

Every run opens with two `ERROR:` lines about the remote port
(`127.0.0.1:0`) — that is the `--remote-debug` flag working, not a failure.
Never drop the flag: without it a script error opens Godot's interactive
debugger and the run hangs at a `debug>` prompt until the timeout.

**Engine not configured:**
"Godot not configured in `project.yaml` or
`.claude/docs/technical-preferences.md`. Run `/setup-engine`, then re-run
`/smoke-check`."

**If the test runner is not available in this environment** (no editor
executable resolved in Phase 1 step 3, runner script not found, etc.), report
clearly:

"Automated tests could not be executed — Godot executable not found (checked
`commands.test`, `engine.path` and `PATH`; set `engine.path`, or put the
editor's full path in `commands.test`). Status will be recorded as NOT RUN.
Confirm test results from your local IDE
or CI pipeline. Until you do, the verdict is NOT ASSESSED — not FAIL, and not
a pass either: nothing has been observed about this build yet."

Do not treat NOT RUN as an automatic FAIL. Record it, and let the person's
manual confirmation in Phase 4 resolve it. Until that confirmation arrives the
verdict is **NOT ASSESSED** (see the verdict rules in Phase 5), which ranks
above both pass values and below FAIL. An unrun suite is not a healthy build; it
is an unknown one, and the two need different follow-ups.

Parse runner output and extract:
- Total tests run
- Passing count
- Failing count
- Names of any failing tests (up to 10; if more, note the count)
- Any crash or error output from the runner itself

**Headless smoke: parse and boot — always run** (the WAIVED path included),
after the import above, with the executable Phase 1 step 3 resolved:

1. **Parse check.** List the scripts: `find <code root> -name '*.gd'` (code root
   per `.claude/docs/code-root-resolution.md`), turned into `res://` paths. Run
   ```bash
   bash .claude/scripts/with-timeout.sh 120 godot --headless --path . -s res://.claude/scripts/godot-parse-check.gd -- res://src/a.gd res://src/b.gd …
   ```
   Exit 0: every script loads. Exit 1: FAIL, naming each `PARSE FAIL:` line.
   Exit 2 (no script given): record `Parse check: NOT RUN — no .gd files in
   the code root`. Never substitute `--check-only`: it fails valid code that
   names an autoload.
2. **Boot check.** Run `commands.smoke` when set, else
   `godot --headless --path . --quit-after 5`, under `with-timeout.sh 120`. It exits 0
   even on a parse error, so read the output: a `SCRIPT ERROR` line is a FAIL,
   and so is `Can't run project: no main scene defined` — the game cannot
   launch; a timeout or any other non-zero exit is a FAIL.

Record `Parse check:` and `Boot check:` each as `PASS — [command] exit 0`,
`FAIL — [reason]`, or `NOT RUN — [reason]`. At the WAIVED level these two and
the live run below are the build check: a check that did not run is named in the
report and never passes on its own.

**Live run through the godot MCP** — the game rendering, not headless. Call
`run_project` (project path: the repo root), wait about 5 seconds, call
`get_debug_output`, then `stop_project`. Always call `stop_project`, even after
an error. Read the debug output:
- an `ERROR`, `SCRIPT ERROR` or `Parse Error` line, a crash, or no output at
  all because the game did not start → `Live run: FAIL — [the first such line]`
- `USER WARNING` / `WARNING` lines only → `Live run: PASS WITH WARNINGS`, naming them
- neither → `Live run: PASS — booted and ran 5 s cleanly`
- the `godot` MCP server is not connected (no `run_project` tool) →
  `Live run: NOT RUN — godot MCP unavailable`

A live-run PASS is evidence the build boots; it does not answer Batch 1 for
the person, who still confirms the critical paths in Phase 4. Need a picture
of a scene? `.claude/scripts/godot-shot.sh <scene> <out.png>`.

---
