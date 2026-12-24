# Tasks

## 1. Rename the floor model and generator

- [x] 1.1 Rename `Dungeon` to `DungeonFloor`, `LevelConfig` to `FloorConfig`, and the existing floor generator to `DungeonFloorGenerator`; update all scripts, scene references, and existing tests together, then verify the project loads and focused generator, session, and world GUT tests pass.
- [x] 1.2 Verify the renamed floor generator retains seeded layout and content, boss-room selection, and final-floor stairs behavior using the existing generator and world GUT tests.

## 2. Create and use a dungeon plan

- [x] 2.1 Add a `Dungeon` plan and `DungeonGenerator` that create one independent non-zero-seeded config per floor using the existing boss depth and growth policy; add GUT tests for complete ordered plans, copied configs, no eager floor generation, and missing-boss failure.
- [x] 2.2 Integrate the plan into procedural-run startup and reset with dungeon-owned configs only; update session GUT tests for startup, reset, missing dungeons, invalid indices, and copy isolation.
- [x] 2.3 Generate only the visited floor from its stored config and retain dungeon-owned progress, boss quest registration, stairs, and per-floor clear rewards; use focused world and quest GUT tests to verify revisits, pickups, boss rewards, and existing German UI text remain unchanged.

## 3. Integration verification

- [x] 3.1 Run the generator, session, procedural-world, achievement-manager, and quest-log GUT tests together; verify seeded floor regeneration, floor transitions, and preserved quest visibility and scoring.

All new GUT tests use Arrange-Act-Assert comments and exactly one act statement.
