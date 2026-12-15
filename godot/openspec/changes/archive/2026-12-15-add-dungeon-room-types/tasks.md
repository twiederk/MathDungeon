# Tasks

## 1. Room Type Model and Content Placement

- [x] 1.1 Add the nested `Room.Type` enum and initialize new rooms to `NORMAL`; add a GUT assertion for the default type and verify the focused dungeon-generator tests pass.
- [x] 1.2 Classify the first and last generated rooms as `STAIRS` and the selected floor-three Chief room as `BOSS` before content generation; remove reserved-room parameters from both placement call chains and skip all non-`NORMAL` rooms while preserving original room indices. Update direct placement tests to set special types explicitly and verify enemies and items avoid both special types while normal rooms remain eligible.
- [x] 1.3 Extend generation tests to assert the assigned room types and preserve seeded content signatures; run the existing GUT suite with `test.bat` from `godot/` and confirm it passes.
