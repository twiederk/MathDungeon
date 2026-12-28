# Proposal

## Why

The remaining files in `classic/` support the current procedural game rather than a separate classic mode. Relocating them makes their ownership clearer and removes the misleading folder.

## What Changes

- Move the player script and hurt sound to `characters/`, together with the existing RPG player scene and sprite from `procedural/`.
- Move the remaining scripts, scenes, and supporting files from `classic/` to `procedural/`, then remove the empty folder.
- Update references and Godot resource metadata so the game and tests continue to work without changing behavior.

Out of scope: gameplay changes, highscore format or storage changes, unrelated asset reorganization, renaming the `classic-world` specification, and rewriting archived change records.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This is a behavior-preserving relocation; existing specifications remain in force.

## Impact

The change affects player resources, world and session components, sound and highscore autoloads, scene references, Godot UID/import metadata, and relevant tests. No new dependencies are needed.
