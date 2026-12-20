# Tasks

## 1. Enemy metadata and scenes

- [ ] 1.0 Before creating scenes, verify that three distinct new sprite sheets for the level-5 boss, level-7 boss and level-7 normal goblin are present in `res://procedural/enemies/goblins` and identify each sheet's role, frame dimensions and layout. If any sheet or mapping is missing, stop and request it; do not substitute existing goblin assets.
- [ ] 1.1 Add exported `EnemyStats.Category` with NORMAL default and BOSS; set the Goblin-König to BOSS level 3 without changing its combat stats or loot. Update existing GUT resource tests to verify legacy NORMAL defaults, King category/level and preserved loot.
- [ ] 1.2 Create two BOSS goblin scenes at levels 5 and 7 and one NORMAL goblin scene at level 7, each with a new stats resource and its own supplied sprite sheet. Give each distinct German player-visible names; verify in GUT that the scenes instantiate, have the intended names, levels and categories, and use the correct sheets and frame layouts.
- [ ] 1.3 Run the focused enemy-stats and goblin-variant GUT tests and confirm the existing game remains runnable before integrating the new scenes.

## 2. Catalog-driven encounters and final-floor navigation

- [ ] 2.1 Move all goblin scenes, including bosses, into the enemy generator catalog. Filter ordinary pools and their level clamp by NORMAL, derive the highest boss floor from BOSS stats, and report a missing boss catalog explicitly. Verify GUT cases for levels 3/5/7, category filtering, the level-7 normal pool and a changed highest boss level.
- [ ] 2.2 Move boss-room selection and placement out of `DungeonGenerator` into `EnemyGenerator`, before ordinary enemies and items are placed; preserve the largest HARD-room and earliest-tie rules for intermediate floors and reserve the last room on the highest floor. Verify GUT cases for floors 3/5/7, non-boss floors, tie/error cases, room-center placement, and absence of random enemies/items in reserved rooms.
- [ ] 2.3 Add `Dungeon.NO_STAIRS: Vector2i = Vector2i(-1, -1)`, initialize `stairs_down_position` to it, and implement `has_stairs_down()` to return false for the sentinel and true for an assigned stairs position. Assign down stairs only on non-final floors, create no down-stair node on the final floor, and reject a down transition there without changing level or reloading. Verify both sentinel and assigned positions in GUT, and that intermediate stairs remain usable without defeating bosses, floor 7 has its boss at the end and no down stairs, and ascending returns to floor 6's down stairs.
- [ ] 2.4 Update existing generator/world regression tests for the moved King scene and new endpoint; verify seeded repeatability and same-run revisits both before and after defeating intermediate and final bosses, including independently cleared ordinary enemies and picked-up items.
- [ ] 2.5 Run focused GUT suites for dungeon generation, procedural world, enemy stats and goblin variants using the project's test runner; ensure new tests use `# arrange`, `# act`, `# assert` with exactly one act statement.
