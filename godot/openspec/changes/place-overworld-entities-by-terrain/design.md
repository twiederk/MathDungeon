# Design

## Context

`Overworld._ready()` generates terrain before the base `WorldLevel` initialization, then places the player. Classification currently returns four typed arrays without retaining them. The scene contains two labeled entrance instances at fixed coordinates; `DungeonEntrance.place_player` suppresses re-entry into the arrival entrance until the player exits it. `GameSession` retains the world seed across scene reloads.

## Goals / Non-Goals

**Goals:** Reuse the classified cells for repeatable placement, retain the existing entrance lifecycle, and handle missing terrain without accidentally leaving scene-default entities active.

**Non-Goals:** Change noise thresholds, guarantee paths, or introduce a new entrance-priority or collision policy.

## Decisions

1. Retain the water, grass, hills and mountains arrays on each overworld instance after classification, replacing all four on every regeneration rather than appending. Keep `_classify_terrain_cells`'s existing returned dictionary usable by its callers and tests. This reuses the terrain data instead of classifying again or persisting it in the session.

2. Select the initial grass cell with a dedicated `RandomNumberGenerator` seeded from the world seed. Derive this same reference cell even on dungeon returns, before choosing entrance positions; use it for entrance distances, not the returned player's position. A private generator avoids perturbing global random state. Select the first minimum in the stable classification order for Manhattan ties; do not filter out closer cells for convenience.

3. Keep the existing entrance instances, IDs, labels, and signal connections. Move each available entrance to the center of the selected tile using the tile map's coordinate conversion and the proper local/global transform. Extract the `active_dungeon == null` condition into a meaningfully named method; initial placement uses the selected grass cell while return placement keeps `DungeonEntrance.place_player` and its arrival guard.

4. Compute placement before interaction can occur. If one required terrain array is empty, make that entrance invisible and non-interactable rather than leaving its scene-default location active. If grass is empty, report an error and keep the player and both entrances invisible and non-interactable at scene defaults. Coordinate this with `WorldLevel._ready()` and its deferred player process-mode update; a hidden node or an early process-mode assignment alone is not sufficient. Restore availability correctly on regeneration.

5. Preserve existing overlap semantics as requested: an entrance overlapping the initial player can activate immediately, and simultaneous entrance signals gain no priority rule. On a return, the existing guard still suppresses the returned-from entrance until exit; a different overlapping entrance can still activate. This avoids changing dungeon interaction beyond placement.

## Risks / Trade-offs

- [Nearest cells can put entrance trigger circles over the starting player or over each other] → Preserve the requested existing behavior and test it explicitly; no minimum-distance filtering or priority rule is introduced.
- [A missing terrain type makes its dungeon unavailable] → Hide and disable only the affected entrance, and exercise both independent missing-terrain cases.
- [No grass can leave an apparently active scene at default coordinates] → Surface an error and test visibility, interaction and player state after base initialization and deferred updates.
- [The separate `fix-overworld-generation-bounds` delta still claims fixed entrances and 256×192 dimensions] → Reconcile that change before syncing or archiving it; do not silently overwrite it here.

## Migration Plan

First retain the arrays while keeping existing placement and the game runnable. Then introduce seeded placement, availability handling and tests together, retaining the existing scene nodes. No save-data migration or new dependencies are needed; reverting the implementation restores fixed placement.
