# Design

## Context

See the proposal for motivation. `DungeonGenerator` currently reserves a floor-3 room and instantiates the King; `EnemyGenerator` holds only ordinary scenes. `ItemGenerator` excludes non-NORMAL rooms. `ProcGenWorld` always instantiates both staircases, and cleared enemies/items are remembered by their generated-array indices for the duration of a run.

The `goblin-only-procedural-dungeon` change has been archived and its Goblin King identity is in the main procedural spec.

## Goals / Non-Goals

**Goals:**
- Keep boss metadata and selection in one catalog while preserving room ordering and reproducibility.
- Represent missing down stairs with a sentinel outside the dungeon's valid tile coordinates.
- Keep each implementation phase runnable and testable.

**Non-Goals:**
- Migrate generated-array indices across game versions or change the existing per-run persistence format.
- Limit the generic level-config API, which is also used to test size growth independently of navigation.

## Decisions

1. **Catalog and stats.** Add a `Category` enum to `EnemyStats`, with `NORMAL` as the default. Keep all goblin packed scenes in `EnemyGenerator`'s catalog, including the King and two new boss scenes. Derive boss level and highest boss floor from their stats; filter NORMAL scenes for ordinary pools and their level clamp. This avoids separate hardcoded floor lists. A missing boss catalog is an explicit generation error, not an arbitrary depth fallback. Create a distinct scene and stats resource for each new goblin, with German names and the specified levels; the King keeps its existing combat stats and loot but changes level from 4 to 3.

2. **Supplied sprite sheets.** Before creating the three scenes, obtain three distinct sprite sheets for the level-5 boss, level-7 boss and level-7 normal goblin in `res://procedural/enemies/goblins`. Inspect each sheet's layout and frame dimensions and build the corresponding scene animations using that sheet. Do not substitute existing goblin sheets, scenes or stats. If the sheets or their intended mapping are unavailable, stop and request them rather than guessing or reusing artwork. Creating or sourcing the sheets is outside this change.

   Within this goblin directory only, NORMAL scene and sprite-sheet basenames use `<race>_<weapon>_<armor>_<shield>`, omitting absent equipment segments (for example `goblin_spear` and `goblin_sword_chain_mail`). BOSS scene and sprite-sheet basenames use `<race>_boss_<level>`, giving `goblin_boss_3`, `goblin_boss_5` and `goblin_boss_7`. Rename the existing King scene and sheet from `goblin_king_red` to `goblin_boss_3`, preserve their contents and behavior, and update scene references, import metadata and tests. Existing NORMAL assets remain unchanged. The convention does not govern stats-resource filenames. Document it in `res://procedural/enemies/rpg_enemies_stats.md`.

3. **Room ownership and order.** After layout and entrances, call the enemy generator before the item generator. It selects and marks a matching intermediate boss room using the existing largest HARD-tier rule and earliest tie break, or marks the last room on the highest boss floor; then it places the boss at the center and skips the room in ordinary placement. `DungeonGenerator` coordinates but does not choose or identify boss rooms. Continue to append the boss after ordinary enemies in a stable order, preserving index-based persistence within a run. Selecting a room consumes no extra random numbers.

4. **Final floor representation.** Define `Dungeon.NO_STAIRS: Vector2i = Vector2i(-1, -1)` and initialize `stairs_down_position` to it. `Dungeon.has_stairs_down()` returns false when `stairs_down_position == NO_STAIRS` and true otherwise. The generator assigns the end position to down stairs only on non-final floors, using the enemy generator's highest boss level rather than inspecting a boss room. Keep the end position as a geometric endpoint. The world instantiates down stairs only when present and rejects an attempted down transition from the final floor without changing level or reloading. Existing up-stair transitions and the spawn-at-end path remain intact; a final floor entered from above always spawns at its up stairs.

5. **Regeneration.** Room selection and scene order are deterministic for the same catalog and seed. Both bosses and ordinary enemies remain in the generated list even when already cleared; the world filters them by the existing per-run index mechanism. This also preserves item pickup state on revisits. Alternative: omit cleared bosses during generation, which shifts subsequent indices.

## Risks / Trade-offs

- [Reordering the catalog or consuming RNG differently changes generated content and indices] → Test same-seed generation and revisit after clearing both a boss and an ordinary enemy; support stability within a run, not across upgrades.
- [Final floor has no down-stairs node] → Test placement, ascent to the preceding floor, spawn-at-end on that preceding floor, and invalid down transitions explicitly.
- [Required sprite sheets are missing or cannot be mapped confidently] → Stop scene creation and request the missing sheets or mapping; do not silently reuse existing goblin art.

## Migration Plan

1. Once the three sprite sheets are available, add the category and three scenes without changing the existing generation flow; keep all existing resources valid and the game runnable.
2. Integrate catalog-driven placement and final-floor navigation together, with focused tests and regression updates.
3. Deploy as a new build; start a new procedural run to avoid carrying generated indices between versions. Roll back by restoring the prior build; no persistent data migration is required.
