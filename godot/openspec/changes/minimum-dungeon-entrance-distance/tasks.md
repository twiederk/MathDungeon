# Tasks

## 1. Entrance placement and coverage

- [ ] 1.1 Update `world/overworld.gd` to select the nearest required-terrain cell at Manhattan distance at least five from the seeded initial start, preserving first-cell ties; verify both dungeon types use the rule with the focused GUT tests.
- [ ] 1.2 Omit an entrance with no eligible cell, emit a diagnostic, and continue placing the other eligible dungeon; verify too-close and empty-terrain cases without a fallback placement, and retain the existing missing-active-entrance return error.
- [ ] 1.3 Update and extend `test/test_ProceduralOverworld.gd` using GUT Arrange-Act-Assert with a single-statement act: cover distances four and five, a diagonal-offset Manhattan case, nearest eligible and tied candidates, independent omission, same-seed recreation, and returning to an entrance; run the focused overworld test script and verify it passes.
