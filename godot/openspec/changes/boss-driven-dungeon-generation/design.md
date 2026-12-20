# Design

## Context

See the proposal for motivation. `DungeonGenerator` currently reserves a floor-3 room and instantiates the King; `EnemyGenerator` holds only ordinary scenes. `ItemGenerator` excludes non-NORMAL rooms. `ProcGenWorld` always instantiates both staircases, and cleared enemies/items are remembered by their generated-array indices for the duration of a run.

The main procedural spec still describes the former Goblin Chief; the completed, unarchived `goblin-only-procedural-dungeon` delta describes the implemented Goblin King instead.

## Goals / Non-Goals

**Goals:**
- Keep boss metadata and selection in one catalog while preserving room ordering and reproducibility.
- Represent missing down stairs explicitly, without using a valid tile such as `(0, 0)` as a sentinel.
- Keep each implementation phase runnable and testable.

**Non-Goals:**
- Migrate generated-array indices across game versions or change the existing per-run persistence format.
- Limit the generic level-config API, which is also used to test size growth independently of navigation.

## Decisions

1. **Catalog and stats.** Add a `Category` enum to `EnemyStats`, with `NORMAL` as the default. Keep all goblin packed scenes in `EnemyGenerator`'s catalog, including the King and two new boss scenes. Derive boss level and highest boss floor from their stats; filter NORMAL scenes for ordinary pools and their level clamp. This avoids separate hardcoded floor lists. A missing boss catalog is an explicit generation error, not an arbitrary depth fallback. Reuse existing sprites and compatible stats/loot for the three new scenes, with distinct German names and the specified levels; the King keeps its existing combat stats and loot but changes level from 4 to 3. Alternative: duplicate floor numbers in the generator, which would drift from stats.

2. **Room ownership and order.** After layout and entrances, call the enemy generator before the item generator. It selects and marks a matching intermediate boss room using the existing largest HARD-tier rule and earliest tie break, or marks the last room on the highest boss floor; then it places the boss at the center and skips the room in ordinary placement. `DungeonGenerator` coordinates but does not choose or identify boss rooms. Continue to append the boss after ordinary enemies in a stable order, preserving index-based persistence within a run. Selecting a room consumes no extra random numbers. Alternative: let `DungeonGenerator` discover bosses, contrary to the requested ownership.

3. **Final floor representation.** Carry an explicit `has_stairs_down` (or equivalently typed optional position) in the generated dungeon, derived from the enemy generator's highest boss level rather than inspecting a boss room. Keep the end position as a geometric endpoint. The world instantiates down stairs only when present and rejects an attempted down transition from the final floor without changing level or reloading. Existing up-stair transitions and the spawn-at-end path remain intact; a final floor entered from above always spawns at its up stairs. Alternative: an invalid coordinate sentinel is error-prone and could be mistaken for an actual tile.

4. **Regeneration.** Room selection and scene order are deterministic for the same catalog and seed. Both bosses and ordinary enemies remain in the generated list even when already cleared; the world filters them by the existing per-run index mechanism. This also preserves item pickup state on revisits. Alternative: omit cleared bosses during generation, which shifts subsequent indices.

## Risks / Trade-offs

- [Reordering the catalog or consuming RNG differently changes generated content and indices] → Test same-seed generation and revisit after clearing both a boss and an ordinary enemy; support stability within a run, not across upgrades.
- [Final floor has no down-stairs node] → Test placement, ascent to the preceding floor, spawn-at-end on that preceding floor, and invalid down transitions explicitly.
- [Older main spec conflicts with the unarchived King delta] → Reconcile the earlier delta before syncing/archiving this change so an older requirement cannot overwrite this one.
- [Reused art makes bosses visually similar] → Give the new scenes distinct German names; bespoke art and balance work are outside this bounded change.

## Migration Plan

1. Add the category and three scenes without changing the existing generation flow; keep all existing resources valid and the game runnable.
2. Integrate catalog-driven placement and final-floor navigation together, with focused tests and regression updates.
3. Deploy as a new build; start a new procedural run to avoid carrying generated indices between versions. Roll back by restoring the prior build; no persistent data migration is required.
