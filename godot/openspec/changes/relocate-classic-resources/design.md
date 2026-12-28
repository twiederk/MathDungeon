# Design

## Context

See the proposal for motivation and scope. The procedural world uses the shared player and map borders; `GameSession`, `Sound`, and `HighscoreManager` are autoloads whose paths currently point to `classic/`. Godot scenes and imported resources also contain path and UID references.

## Goals / Non-Goals

**Goals:** Keep the game runnable after each phase, preserve resource identity and existing runtime behavior, and remove `classic/`.

**Non-Goals:** Rename classes or autoloads, change game logic, migrate highscores, or reorganize resources outside the agreed player files and `classic/`.

## Decisions

1. Move `player.gd`, `hurt_player.mp3`, `rpg_player.tscn`, and `rpg_player.png` to `characters/`, including their associated UID or import metadata. Keep the shared `sound.gd` and `sound.tscn` in `procedural/` with the other remaining classic files. This groups player-specific assets while preserving the shared sound service. Leaving the player scene and sprite in `procedural/` was rejected because their ownership is the player.
2. Move the remaining classic files to the root of `procedural/` without renaming them. Update autoload and scene resource paths and any other active references in the same phase as each move. Retain existing UIDs and import settings, and allow Godot to refresh generated import data. Moving the shared files to new unrelated folders would expand scope.
3. Use two independently runnable phases: first relocate the player resources and update the sound and world scenes; then move all remaining classic resources and update their references. Verify Godot imports and the affected paths resolve after each phase, and run the existing GUT suite after the second. Preserve highscore user-file paths and check existing highscore behavior.
4. Treat archived change records as historical documentation and generated `.godot/` data as cache, not active source references. The relocation does not change specification behavior, so no delta specs are needed.

## Risks / Trade-offs

- [Stale autoload, scene, or import paths] -> Search active project files, reimport with Godot, and verify both procedural scenes load.
- [UID or import settings change] -> Preserve sidecars and resource UIDs, then check the imported player sprite and hurt sound resolve correctly.
- [A shared class stops loading or a highscore is lost] -> Run the existing session, world, player-related and highscore tests, plus the full GUT suite; retain the existing `user://` paths.

## Migration Plan

Move player resources and update references as one phase, then move the other classic files and update references as the second. Validate each phase before proceeding. Roll back the moves and associated reference updates together if a phase cannot be made runnable.
