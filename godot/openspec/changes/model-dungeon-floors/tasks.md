# Tasks

## 1. Rename the floor model and generator

- [ ] 1.1 Rename `Dungeon` to `DungeonFloor`, `LevelConfig` to `FloorConfig`, and the existing floor generator to `DungeonFloorGenerator`; update all scripts, scene references, and existing tests together, then verify the project loads and focused generator, session, and world GUT tests pass.
- [ ] 1.2 Verify the renamed floor generator retains seeded layout and content, boss-room selection, and final-floor stairs behavior using the existing generator and world GUT tests.

## 2. Create and use a dungeon plan

- [ ] 2.1 Add a `Dungeon` plan and `DungeonGenerator` that create one independent non-zero-seeded config per floor using the existing boss depth and growth policy; add GUT tests for complete ordered plans, copied configs, no eager floor generation, and missing-boss failure.
- [ ] 2.2 Integrate the plan into procedural-run startup and reset while retaining the shared config policy and the stable on-demand cache for positive indices beyond the plan; update session GUT tests for startup, reset, invalid indices, copy isolation, and out-of-plan requests.
- [ ] 2.3 Generate only the visited floor from its stored config and retain session progress, boss quest registration, stairs, and per-floor clear rewards; use focused world and quest GUT tests to verify revisits, pickups, boss rewards, and existing German UI text remain unchanged.

## 3. Integration verification

- [ ] 3.1 Run the generator, session, procedural-world, achievement-manager, and quest-log GUT tests together; verify seeded floor regeneration, floor transitions, and preserved quest visibility and scoring.

All new GUT tests use Arrange-Act-Assert comments and exactly one act statement.
