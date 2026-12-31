# Tasks

## 1. Entrance placement and coverage

- [x] 1.1 Update `world/overworld.gd` to consider goblin then slime and select each nearest required-terrain cell at Manhattan distance at least five from the seeded initial start and every already placed entrance, preserving first-cell ties; verify both dungeon types use the rule with the focused GUT tests.
- [x] 1.2 Omit an entrance with no eligible cell, emit a diagnostic, and continue considering later dungeons; verify cells too close to the start or an existing entrance and empty-terrain cases without a fallback placement, and retain the existing missing-active-entrance return error.
- [x] 1.3 Update and extend `test/test_ProceduralOverworld.gd` using GUT Arrange-Act-Assert with a single-statement act: cover distances four and five from both the start and an existing entrance, a diagonal-offset Manhattan case, nearest eligible and tied candidates, omission, same-seed recreation, and returning to an entrance without triggering another; run the focused overworld test script and verify it passes.
