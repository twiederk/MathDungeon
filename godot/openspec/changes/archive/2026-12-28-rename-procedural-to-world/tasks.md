# Tasks

## 1. Rename and verify the world resources

- [x] 1.1 Move `res://procedural` to `res://world` and update active path references, project autoloads, tests, and directly affected documentation together. Verify the old directory is gone, all files and UID sidecars are retained, and active files contain no stale folder paths; exclude OpenSpec archives and generated cache from the search.
- [x] 1.2 Reimport the project in Godot and verify moved resources, autoloads, and both overworld and dungeon scenes load without errors. Inspect the relocation diff to ensure behavior and data changed only where required for paths.
- [x] 1.3 Run `test_ING.bat` and verify the GUT summary passes, including existing start-menu, overworld, dungeon-transition, and quest-log tests. No player-visible text or new gameplay behavior is intended.
