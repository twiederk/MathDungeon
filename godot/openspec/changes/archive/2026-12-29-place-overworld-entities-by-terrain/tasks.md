# Tasks

## 1. Retain classified terrain

- [x] 1.1 Store all four classification arrays on the overworld instance and clear and repopulate them on regeneration; verify classification and regeneration with GUT tests.
- [x] 1.2 Run the focused overworld terrain tests and confirm the existing terrain and fixed placement still work before continuing.

## 2. Seeded player and entrance placement

- [x] 2.1 Remove the two prepared entrance nodes from the overworld scene; dynamically instantiate and configure entrances under `Locations`, connect each signal once, and replace generated entrances on regeneration. Verify with GUT tests that the uninitialized scene contains no prepared entrances and regeneration produces no duplicates.
- [x] 2.2 Replace hardcoded placement with a world-seeded grass start, a named no-active-dungeon predicate, and minimum-Manhattan mountain and hills entrance placement with stable tie-breaking; verify with GUT tests for grass membership, both terrain memberships, true minimum distance and tie cases.
- [x] 2.3 Omit an entrance when its terrain is absent; report an error and return to the start menu without creating entrances when grass is absent. Verify both missing dungeon terrains independently and missing grass during initial generation and regeneration with GUT tests.
- [x] 2.4 Preserve labeled entrance identity, existing signal handling and the returned-from entrance guard; verify with GUT tests for same-seed scene recreation, returning to the correct entrance, initial overlapping triggers and the existing return/re-entry flow. Update the existing fixed-entrance test to check dynamic identity and labels rather than fixed positions.
- [x] 2.5 Write new and changed GUT tests using Arrange-Act-Assert with exactly one act statement; run the focused overworld tests and verify no player-visible text changes.

## 3. Integration

- [x] 3.1 Run `test_ING.bat` using the provided Godot executable and confirm the complete GUT suite passes, including the goblin/slime round-trip tests.
