# Design

## Context

See proposal.md for motivation. `procedural/proc_gen_world.gd` extends `WorldLevel` in `classic/world_level.gd`, and the procedural scene uses `classic/map_borders.tscn`; `project.godot` also loads shared services from `classic/`. Procedural item and enemy resources currently reference scripts in the top-level `items/` and `enemies/` folders. Other top-level assets remain referenced by character setup, UI, audio, and companion behavior.

## Goals / Non-Goals

**Goals:**
- Remove the classic maps and resources that are not used by procedural gameplay.
- Put scripts consumed by procedural item/enemy resources under the corresponding procedural folders and update references.
- Keep shared services, procedural runtime dependencies, and tests for retained behavior intact.

**Non-Goals:**
- Delete a shared folder just to make its path disappear; preserve any content still required by procedural gameplay.
- Replace `WorldLevel`, `GameSession`, sound, or map-border functionality as part of this cleanup.

## Decisions

### Determine removals from active references

Use scene/resource paths, script class dependencies, and project autoloads to distinguish classic-only content from shared runtime dependencies. Remove unreferenced classic-only files from the named top-level folders, but retain referenced files and their containing folders. This is safer than deleting the six folders wholesale, which would break current character setup, UI, and procedural resources.

### Relocate procedural item/enemy script dependencies before deleting assets

Move only the item and enemy scripts that procedural resources depend on into `procedural/items/` and `procedural/enemies/`, preserving associated UID files and updating all remaining resource references. Do not move unrelated assets or shared systems. An alternative was to leave scripts in their current root folders; that would retain an unnecessary dependency from procedural content on the classic-era folder layout.

### Remove classic-only tests without dropping shared coverage

Delete tests that exclusively load retired classic scenes or resources. For mixed tests, remove only classic-specific cases and retain assertions for shared `WorldLevel`, procedural HUD, item/enemy resources, and achievement behavior. Keep or adapt tests for scripts relocated into procedural folders.

## Risks / Trade-offs

- **A stale resource path can prevent Godot from loading a scene or resource** → Search for old paths after relocation and run a headless editor import before the GUT suite.
- **A test may cover both classic content and still-supported behavior** → Inspect each test's remaining purpose; delete only classic-only tests and keep focused procedural/shared assertions.
- **A named folder may remain after cleanup because it contains active procedural dependencies** → Treat this as intentional under the classic-only scope; do not broaden the change into migration of every dependency.

## Migration Plan

1. Move procedural-consumed item/enemy scripts, update references and dependent tests, then run a headless import and focused procedural item/enemy tests. The game remains runnable with classic scenes still present.
2. Remove the four classic scenes and only the assets and tests made obsolete by their removal. Update any remaining runtime/test references and the classic-world spec delta.
3. Run the headless import and the GUT suite, then confirm the procedural world, item/enemy resources, character setup, and highscore behavior still load and pass.

Rollback consists of restoring the moved files and references together, then restoring only the removed classic-only assets and tests; do not roll back shared procedural changes independently.
