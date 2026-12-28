# Design

## Context

See the proposal for motivation. Item scenes, resources and enemy loot definitions contain path references and Godot UIDs. Scripts preload items, and the item atlas has import metadata. The destination already contains shared item scripts and pickup sounds.

## Goals / Non-Goals

**Goals:** Consolidate item content without breaking loading, loot generation, pickup behavior, or existing resource identities.

**Non-Goals:** Change gameplay, resource names, existing destination assets, or historical archived changes.

## Decisions

1. Move the entire source directory's contents into `items/`, retaining filenames and sidecars. Check for collisions immediately before moving and stop rather than overwrite existing files. Nesting the content in a new subdirectory would not achieve the requested consolidation.
2. Update active references together with the move, including scene and resource paths, script preloads, tests, texture import source paths, and the two item documents. Preserve script and scene UIDs and import settings, allowing Godot to refresh generated import data. Keep archived change records and `.godot/` cache outside the source-reference cleanup.
3. Perform the relocation and its dependent reference updates as one runnable phase, because partial moves can leave resource dependencies broken. Import the project with Godot and check that moved item resources, procedural scenes and enemy loot resolve; then run the existing GUT suite with `test_ING.bat`. No new behavior is introduced, so no new behavioral tests or delta specs are required.

## Risks / Trade-offs

- [A filename collision could overwrite an existing item] -> Check the complete source and destination immediately before moving; stop on collisions.
- [A stale path or changed UID could break loading] -> Search active project files, preserve UID/import metadata, reimport, and verify moved resources and procedural scenes load.
- [Loot or starting equipment could silently change] -> Preserve file contents apart from paths and run the existing item, enemy, character and procedural tests in the full suite.

## Migration Plan

Move the files and update all dependent references together, then reimport and verify. If the relocation cannot be made runnable, roll back the file moves and corresponding path updates together.
