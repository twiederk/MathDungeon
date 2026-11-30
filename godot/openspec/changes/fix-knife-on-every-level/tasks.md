# Tasks

## 1. Phase 1: Keep weapon levels above the "all levels" marker

- [ ] 1.1 In `godot/items/weapon_resource.gd` change `get_level()` to return `maxi(1, damage * 2 - 2)`. Verify: a new GUT test in `test_ItemResource.gd` (arrange / single-statement act / assert) shows that a weapon with damage 1 has level 1, and the existing damage 3 test still returns 4.
- [ ] 1.2 In `godot/test/test_DungeonGenerator.gd` update `test_item_pools_follow_level_and_room_tier` so the knife only appears in the rows for dungeon levels 1 (all tiers) and 2 (easy), and not in the rows for levels 5 to 1000. Verify: the test fails without task 1.1 and passes with it; add rows for level 2 (easy contains the knife, medium and hard do not) and level 3.

## 2. Phase 2: Check the whole flow

- [ ] 2.1 Run the complete GUT suite with `godot\test_ING.bat` (or `godot\test.bat`). Verify: all tests pass.
- [ ] 2.2 Play manually: start a procedural run and look at the items on levels 1 to 4. Verify: no knife is found from level 3 on, healing potions still appear on every level.
