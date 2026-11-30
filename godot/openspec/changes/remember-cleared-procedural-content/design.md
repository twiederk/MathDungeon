# Design

## Context

Procedural levels are rebuilt from a stored `LevelConfig` (seed) each time the player enters them, via a scene reload of `proc_gen_world.tscn`. Generation is deterministic: the same config yields the same ordered `dungeon.enemies` and `dungeon.items` arrays (covered by `test_progression_regeneration_is_deterministic`). Generated enemies and items have no stable node path, so the DungeonCrawler approach (store the freed node's path, free the matching nodes in `_ready`) cannot be copied directly. See proposal.md for motivation.

Run-scoped procedural state already lives in `ProceduralGameSession` (level index, level configs, spawn flag) and is cleared by `reset_procedural_progression()`, which both `start_procedural_run()` and `GameSession.reset()` call.

## Goals / Non-Goals

**Goals:**
- Same idea as `LevelStats`: a small record of "what is already gone", consulted when a level is loaded.
- Reuse the existing run-scoped lifetime, so no new reset paths are needed.

**Non-Goals:**
- Persisting to the save file.
- Changing the generators or the seeds.

## Decisions

**Identify content by generation index, not node path.** Each generated enemy/item is identified by its index in `dungeon.enemies` / `dungeon.items`. Alternative: use the node position as key. Rejected: positions are floats after scaling and an index is simpler and exact. The index is attached to the node with `set_meta("generated_index", i)` while placing, so handlers can read it back. Dropped loot never gets this meta and is therefore ignored automatically (matches the "loot drops are not remembered" requirement).

**Store state in `ProceduralGameSession`.** Two dictionaries keyed by level index, `cleared_enemies: Dictionary[int, Array[int]]` and `picked_up_items: Dictionary[int, Array[int]]`, with small functions `mark_enemy_cleared(level, index)`, `mark_item_picked_up(level, index)`, `is_enemy_cleared(level, index)`, `is_item_picked_up(level, index)`. `reset_procedural_progression()` clears them. `GameSession` gets thin forwarding functions like for the other procedural state. Alternative: a new autoload like `LevelStats`. Rejected: it would need its own reset wiring, while this class is already reset in the right places.

**Filter when placing, not after.** In `ProcGenWorld._place_enemies` / `_place_items`, a remembered index is skipped; the already instantiated (not yet in the tree) node is freed with `free()`. This runs before `WorldLevel._ready()`, so signals, the achievement registration (`register_locations`) and the quiz never see the removed nodes. Alternative: free them in `_ready` as DungeonCrawler does. Rejected: freeing before they enter the tree avoids their `_ready`, signal connections and a frame where they exist.

**Record enemies on `defeated`, items after `execute()`.** `ProcGenWorld` connects each placed enemy's `defeated` signal to a handler that marks its index. `defeated` is emitted by `Enemy.hurt()` when hit points reach 0, right before the quiz frees the enemy. For items, `ProcGenWorld` overrides `_on_item_picked_up`: it calls `super`, then marks the index only if `item.is_queued_for_deletion()`. This is needed because `HealingPotion.execute()` frees itself only when the potion was actually added; recording on the `item_picked_up` signal alone would lose a potion that stayed on the floor. Alternative: `tree_exiting`. Rejected: it also fires on scene changes and would mark everything as cleared.

**Level key.** Use `GameSession.get_procedural_level()`, the same key as the level configs.

## Risks / Trade-offs

- [Generation order changes (e.g. someone changes the generators) while a run is going] → Not possible mid-run; state is memory-only and cleared on every run start.
- [Location clear bonus: `AchievementManager` tracks "remaining enemies" per location by instance id and all procedural levels share the location `dungeon_procedural`. Enemies from an earlier visit that were never defeated leave stale ids behind, so the bonus can never complete after a revisit] → This already happens today (enemies are re-instantiated with new ids on every visit). It is not made worse and is left out of scope; it may deserve its own change. A positive side effect: a fully cleared level places no enemies, so its bonus cannot be farmed again.
- [Stairs transition frees enemies before `defeated` is handled] → Not an issue: `defeated` is emitted synchronously inside `hurt()` during the quiz, long before any stairs can be used.
