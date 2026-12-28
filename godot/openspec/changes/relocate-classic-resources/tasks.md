# Tasks

## 1. Player resources

- [ ] 1.1 Move `classic/player.gd` and `classic/hurt_player.mp3`, and `procedural/rpg_player.tscn` and `procedural/rpg_player.png`, with their UID/import sidecars, into `characters/`; update all active references and import source paths. Verify Godot imports the project and both procedural world scenes load with the player and hurt sound resolved.

## 2. Shared resources

- [ ] 2.1 Move all remaining files from `classic/` into `procedural/`, preserving script UIDs, scene UIDs and import settings; update autoload, scene and other active references and remove the empty folder. Verify Godot imports the project, both procedural world scenes load, and active project files contain no references to `res://classic/`.
- [ ] 2.2 Verify existing session, world and highscore behavior, including the unchanged highscore storage paths, by running the full GUT suite with `test_ING.bat` and checking its test summary.
