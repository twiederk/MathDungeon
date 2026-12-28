# Design

## Context

See the proposal for motivation. The source contains shared enemy scripts and goblin and slime subdirectories; the destination already contains sound and hit-effect resources. Enemy scenes, stats, generator preloads, tests and texture import metadata refer to the current paths.

## Goals / Non-Goals

**Goals:** Preserve enemy resources, behavior, loot, Godot identities and existing destination content while consolidating enemy files.

**Non-Goals:** Rename assets, alter enemy stats or loot, change gameplay, or rewrite archived changes.

## Decisions

1. Move the source contents to `enemies/`, retaining the existing relative paths of `goblins/` and `slimes/`. Check for file and directory conflicts immediately before moving and stop rather than overwrite existing content. Nesting everything under another directory would not produce the requested layout.
2. Update active source references in scenes, resources, scripts, tests and enemy documentation together with the move. Preserve `.uid` files, embedded scene/resource UIDs, shader UIDs and import settings; let Godot regenerate derived import paths. Archived changes and `.godot/` cache are not active source references. Update the main dungeon specification through the delta during the normal OpenSpec sync/archive workflow.
3. Keep the relocation and its dependent reference updates in one runnable phase. Reimport using Godot, repeat verification after its caches refresh if necessary, load all moved enemy scenes and stat resources, check sprite/shader and loot references, and load both procedural worlds. Run the existing full GUT suite with `test_ING.bat`. No new gameplay behavior is introduced, so no additional behavioral tests are required.

## Risks / Trade-offs

- [An existing destination file or directory conflicts with a move] -> Check the entire relative tree immediately before moving and stop on conflicts.
- [Stale path or UID caches hide a broken resource] -> Preserve metadata, reimport, search active project files for old paths and check the moved scenes and resources resolve at their new paths.
- [Enemy generation, animations or loot change accidentally] -> Preserve contents except path updates and validate moved resources plus the existing generator, enemy and combat tests.

## Migration Plan

Move the source contents and update dependent references together, then import and verify the project and run tests. If the relocation cannot be made runnable, roll back the file moves and corresponding path updates together.
