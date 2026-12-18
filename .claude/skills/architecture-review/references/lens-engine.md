# Lens: the engine specialist's second look (Phase 5)

Read after the engine audit, once an engine is set. It holds what
`godot-specialist` checked; you apply it here.

## How to look

Go through every ADR with engine-specific decisions or a `Post-Cutoff APIs Used`
field, the engine reference docs, and the audit findings above, and:

1. Confirm or challenge each audit finding.
2. Find engine anti-patterns the audit missed: an ADR can use only current APIs
   and still pick the wrong tool for the job. The lists below are the usual ones;
   they are prompts, not the limit.
3. Flag an ADR that assumes behaviour the pinned version does not have.

Every API or version claim comes from the engine reference,
`docs/engine-reference/godot/*.md` and `docs/engine-reference/godot/modules/*.md`
(`VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`,
`current-best-practices.md`, the modules). An anti-pattern that is engine
practice rather than an API fact may come from these lists; an API behaviour the
reference does not cover is marked `unverified`, never asserted from memory.

## Godot

- The wrong node type for the job: a `RigidBody` driven by setting its position
  each frame (use `CharacterBody` or `AnimatableBody`), physics bodies or
  `RayCast`s for a pure overlap check (`Area`), individual nodes for hundreds of
  identical meshes (`MultiMeshInstance`), a `Timer` node per entity for many
  entities, `Node` where `RefCounted` or a `Resource` would do.
- Work every frame where events would do; per-frame logic in `_process` that
  belongs in `_physics_process`, or the reverse.
- Long `get_node()` paths to distant nodes instead of signals, groups or exported
  references; "call down, signal up" broken.
- Autoloads as a dumping ground, or depending on scene state; game state in more
  than one autoload.
- Shared data hard-coded in scripts instead of `Resource`/`.tres`; path-based
  references where a UID would survive a rename.
- Many short-lived instances (projectiles, enemies) with no pooling.

## Output

Write the findings under `### Engine Specialist Findings`, each naming the ADR
and the reference file behind it (or `unverified`). They weigh the same as the
audit's findings in the verdict.
