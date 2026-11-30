# Tasks

## 1. Phase 1: Remember cleared content in the session

- [x] 1.1 In `godot/classic/procedural_game_session.gd` add per-level storage for cleared enemy and picked-up item indices, with `mark_*` / `is_*` functions, and clear it in `reset_procedural_progression()`. Verify: new GUT tests in `test_GameSession.gd` (arrange / single-statement act / assert) show that marked indices are reported per level, unmarked ones are not, and `start_procedural_run()` / `reset()` forget them.
- [x] 1.2 In `godot/classic/game_session.gd` add thin forwarding functions for the new session functions, following the existing procedural forwarders. Verify: a GUT test calls them through `GameSession` and the existing `test_GameSession.gd` tests still pass.

## 2. Phase 2: Skip remembered content when generating a level

- [x] 2.1 In `godot/procedural/proc_gen_world.gd` set `generated_index` meta on each enemy and item while placing them, and free and skip those whose index is remembered for the current level (`_place_enemies`, `_place_items`). Verify: GUT tests in `test_ProcGenWorld.gd` mark an enemy and an item, build the world and assert that they are missing from `enemies_root` / `items_root` while the others are present.

## 3. Phase 3: Record defeats and pick-ups

- [x] 3.1 In `proc_gen_world.gd` connect each placed enemy's `defeated` signal to a handler that marks its `generated_index` for the current level. Verify: a GUT test emits `defeated` on a generated enemy and asserts the session reports it as cleared; an enemy without the meta (loot-like) is ignored.
- [x] 3.2 In `proc_gen_world.gd` override `_on_item_picked_up` to call `super`, then mark the item's `generated_index` only if `item.is_queued_for_deletion()`. Verify: GUT tests for a picked-up sword (marked) and a healing potion that is not taken (not marked), and for dropped loot without meta (ignored).

## 4. Phase 4: Check the whole flow

- [x] 4.1 Run the complete GUT suite with `godot\test.bat`. Verify: all tests pass.
- [x] 4.2 Play manually: defeat an enemy and pick up an item on level 1, go down and back up. Verify: the layout is unchanged, the defeated enemy and the picked-up item are gone, the rest remains; start a new run and verify everything is back.

## Workflow follow-up

- Archive this change after the manual check passes, so the requirements are merged into `openspec/specs/procedural-dungeon/spec.md`.
