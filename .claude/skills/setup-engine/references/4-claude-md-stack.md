# /setup-engine — Section 4: Update CLAUDE.md Technology Stack

> Part of `/setup-engine`. `SKILL.md` names when to read this file; the settings it
> resolved and the rules under its later headings still apply here.

## 4. Update CLAUDE.md Technology Stack

### Language Selection

Ask the user which language to use **before** showing the proposed Technology Stack:

> "Godot supports two primary languages:
>
>   **A) GDScript** — Python-like, Godot-native, fastest iteration. Recommended default.
>   **B) C#** — .NET 8+, stronger IDE tooling (Rider / Visual Studio), slight performance advantage on heavy logic. Needs the .NET build of Godot.
>   **C) Both** — GDScript for gameplay/UI scripting, C# for performance-critical systems. Advanced setup — requires .NET SDK alongside Godot.
>
> Which will this project primarily use?"

Then ask: "Will the project ship native C++ through **GDExtension**?" — `[A] No, not
now (Recommended)` / `[B] Yes`. GDExtension is a native extension layer, not a
scripting language: a yes adds "C++ via GDExtension (native modules)" to the
Language line and nothing else; it can be added later.

Record both choices. They determine the CLAUDE.md template, naming conventions, specialist routing, and which agent writes code files throughout the project.

---

Read `CLAUDE.md` and show the user the proposed Technology Stack changes.
Ask: "May I write these engine settings to `CLAUDE.md`?"

Wait for confirmation before making any edits.

Update the Technology Stack section, replacing the `[CHOOSE]` placeholders with the actual values:

Use the template matching the language chosen above. See `references/godot-language-config.md` (**A1**) for all three variants (GDScript, C#, Both).

### Engine reference import

In the same CLAUDE.md write, set the **Engine Version Reference** import. Find the `ENGINE-REFERENCE-IMPORT` comment. With an
`@docs/engine-reference/<engine>/VERSION.md` line under it, Edit that line to point
at `godot`. With none (the template ships with no import until an engine is set), insert the line
on its own right after the comment's closing `-->`:
`@docs/engine-reference/godot/VERSION.md`

It is idempotent: a line already pointing there is left as it is. (The target `docs/engine-reference/godot/`
directory is created in Section 7, Populate Engine Reference Docs, if it does not yet exist.)

---
