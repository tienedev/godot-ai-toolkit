# /setup-engine — Section 3: Look Up Current Version

> Part of `/setup-engine`. `SKILL.md` names when to read this file; the settings it
> resolved and the rules under its later headings still apply here.

## 3. Look Up Current Version

- If a version was provided (argument, `engine.version`, or `project.godot`), use it
- Otherwise use **4.8**, the toolkit's pinned version. If a web search shows a
  newer stable Godot, say so in one line and ask: "Pin 4.8 (the toolkit default)
  or [newer]?"

### Check the chosen version against what is actually installed

A version found by web search is what exists, not what the user has. Pinning
one they cannot run means every later instruction — build, test, smoke, the
engine reference docs — targets an engine that is not on the machine.

Probe for the binary (Bash), and treat failure as unknown, never as absent:
`godot --version`, else look for `godot`/`Godot_v*` on PATH or in the platform's
usual install location (macOS: the binary inside the bundle,
`Godot.app/Contents/MacOS/Godot`, under `/Applications` or `~/Applications`).

Keep the executable the probe found (and whether bare `godot --version` ran —
that is, `godot` is on `PATH`): Section 5.5.1 writes it into `commands.*` and
`engine.path`.

Then:
- **Match** — say so in one line and continue.
- **Mismatch** — state both versions and ask, offering three options: pin the
  installed version, pin the newer one and upgrade later, or pin the newer one
  deliberately. Record the answer; do not pick silently.
- **Not found / probe failed** — report `installed version NOT DETERMINED` and
  continue with the chosen version. Do **not** report this as "no engine
  installed": a probe that could not run has not established absence.

Whatever the outcome, write it into Section 7's `VERSION.md` as an
`Installed at pin time` row, so a later reader can tell a deliberate
version-ahead pin from an accident.

---
