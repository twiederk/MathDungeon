# Tasks

## 1. Consolidate item resources

- [x] 1.1 Check for destination collisions, then move all content of `res://procedural/items` into `res://items` with UID and import sidecars; update active references, affected tests and item documentation, and remove the empty source directory. Verify no active references to the old path remain, Godot imports the project, and the moved item scenes and resources, procedural world scenes, and enemy loot resources load.
- [x] 1.2 Run the full GUT suite with `test_ING.bat` and check its summary to verify item, character, enemy loot and procedural behavior remains unchanged.
