# Tasks

## 1. Consolidate enemy resources

- [x] 1.1 Check the destination tree for conflicts, then move all content of `res://procedural/enemies` into `res://enemies`, preserving subdirectories, UID/import sidecars and existing destination files. Update active references, affected tests and enemy documentation; remove the empty source directory. Verify no active source references to the old path remain, Godot imports the project, and all moved enemy scenes and stat resources, their sprite/shader and loot references, and both procedural world scenes load.
- [x] 1.2 Run the full GUT suite with `test_ING.bat` and check its summary to verify enemy, combat, loot and procedural generation behavior is unchanged. Validate the OpenSpec change and its dungeon path delta.
