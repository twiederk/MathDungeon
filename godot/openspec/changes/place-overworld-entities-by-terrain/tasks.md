# Tasks

## 1. Retain classified terrain

- [ ] 1.1 Store all four classification arrays on the overworld instance and replace them on regeneration without changing the returned dictionary or terrain rendering; verify with GUT tests comparing retained arrays to classification results and checking regeneration does not retain stale cells.
- [ ] 1.2 Run the focused overworld terrain tests and confirm the existing terrain and fixed placement still work before continuing.

## 2. Seeded player and entrance placement

- [ ] 2.1 Remove the two prepared entrance nodes from the overworld scene; dynamically instantiate and configure entrances under `Locations`, connect each signal once, and replace generated entrances on regeneration. Verify with GUT tests that the uninitialized scene contains no prepared entrances and regeneration produces no duplicates.
- [ ] 2.2 Replace hardcoded placement with a world-seeded grass start, a named no-active-dungeon predicate, and minimum-Manhattan mountain and hills entrance placement with stable tie-breaking; verify with GUT tests for grass membership, both terrain memberships, true minimum distance and tie cases.
- [ ] 2.3 Omit an entrance when its terrain is absent; report an error and disable the player without creating entrances when grass is absent, including after deferred base initialization. Verify both missing dungeon terrains independently, missing grass, and restored availability after regeneration with GUT tests.
- [ ] 2.4 Preserve labeled entrance identity, existing signal handling and the returned-from entrance guard; verify with GUT tests for same-seed scene recreation, returning to the correct entrance, initial overlapping triggers and the existing return/re-entry flow. Update the existing fixed-entrance test to check dynamic identity and labels rather than fixed positions.
- [ ] 2.5 Write new and changed GUT tests using Arrange-Act-Assert with exactly one act statement; run the focused overworld tests and verify no player-visible text changes.

## 3. Integration

- [ ] 3.1 Run `test_ING.bat` using the provided Godot executable and confirm the complete GUT suite passes, including the goblin/slime round-trip tests.
