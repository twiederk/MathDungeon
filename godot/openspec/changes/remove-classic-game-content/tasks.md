# Tasks

## 1. Relocate procedural item and enemy dependencies

- [ ] 1.1 Move the item/enemy scripts still referenced by `procedural/items/` and `procedural/enemies/` into their matching procedural folders, preserve UID sidecars, update all live references, and verify a headless Godot editor import succeeds with no stale script paths.
- [ ] 1.2 Update retained GUT tests that refer to relocated scripts or resources and run the affected procedural item/enemy tests with `test.bat`.

## 2. Remove classic-only scenes and resources

- [ ] 2.1 Remove `classic/overworld.tscn`, `classic/nether.tscn`, `classic/ancient_city.tscn`, and `classic/end.tscn`, plus only classic-only resources from `animals/`, `characters/`, `companions/`, `enemies/`, `items/`, and `locations/`; keep any file still used by procedural gameplay and verify no references to removed paths remain and Godot imports the project.
- [ ] 2.2 Delete tests used only by retired classic content and remove classic-only cases from mixed tests while retaining procedural/shared assertions; run the affected GUT tests with `test.bat`.

## 3. Verify the remaining game

- [ ] 3.1 Run a clean headless Godot import and the full GUT suite with `test.bat`; smoke-test procedural startup/gameplay and confirm character setup, item/enemy resources, and highscore behavior still work.
