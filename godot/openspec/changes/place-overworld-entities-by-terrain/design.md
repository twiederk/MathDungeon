# Design

## Context

`Overworld._ready()` generates terrain before the base `WorldLevel` initialization, then places the player. Classification currently returns four typed arrays without retaining them. The scene contains two labeled entrance instances at fixed coordinates; `DungeonEntrance.place_player` suppresses re-entry into the arrival entrance until the player exits it. `GameSession` retains the world seed across scene reloads.

## Goals / Non-Goals

**Goals:** Reuse the classified cells for repeatable placement, create entrances dynamically, and handle missing terrain without leaving entities active at default positions.

**Non-Goals:** Change noise thresholds, guarantee paths, or introduce a new entrance-priority or collision policy.

## Decisions

1. Retain the water, grass, hills and mountains arrays on each overworld instance after classification, replacing all four on every regeneration rather than appending. Keep `_classify_terrain_cells`'s existing returned dictionary usable by its callers and tests. This reuses the terrain data instead of classifying again or persisting it in the session.

2. Select the initial grass cell with a dedicated `RandomNumberGenerator` seeded from the world seed. Derive this same reference cell even on dungeon returns, before choosing entrance positions; use it for entrance distances, not the returned player's position. A private generator avoids perturbing global random state. Select the first minimum in the stable classification order for Manhattan ties; do not filter out closer cells for convenience.

3. Remove the two prepared entrance nodes from the overworld scene. Instantiate the existing dungeon entrance scene for each available dungeon, configure its existing ID and German label before adding it under `Locations`, connect its signal once, and position it at the center of the selected tile using the tile map's coordinate conversion and the proper local/global transform. On regeneration, replace only the generated entrance nodes so duplicates and stale positions do not accumulate. Extract the `active_dungeon == null` condition into a meaningfully named method; initial placement uses the selected grass cell while return placement keeps `DungeonEntrance.place_player` and its arrival guard.

4. Compute placement before interaction can occur. If one required terrain array is empty, do not create its entrance. If grass is empty, report an error, create no entrances, and keep the player invisible and non-interactable at the scene default. Coordinate this with `WorldLevel._ready()` and its deferred player process-mode update; a hidden node or an early process-mode assignment alone is not sufficient. Restore availability correctly on regeneration.

5. Preserve existing overlap semantics as requested: an entrance overlapping the initial player can activate immediately, and simultaneous entrance signals gain no priority rule. On a return, the existing guard still suppresses the returned-from entrance until exit; a different overlapping entrance can still activate. This avoids changing dungeon interaction beyond placement.

## Risks / Trade-offs

- [Nearest cells can put entrance trigger circles over the starting player or over each other] → Preserve the requested existing behavior and test it explicitly; no minimum-distance filtering or priority rule is introduced.
- [A missing terrain type makes its dungeon unavailable] → Omit only the affected entrance, and exercise both independent missing-terrain cases.
- [No grass can leave an apparently active scene at default coordinates] → Surface an error and test visibility, interaction and player state after base initialization and deferred updates.
- [The current main spec still claims fixed entrances and 256×192 dimensions] → Reconcile the affected terrain scenarios in this change's delta when it is synced.

## Migration Plan

First retain the arrays while keeping existing placement and the game runnable. Then replace the prepared scene nodes with dynamically created entrances and introduce seeded placement, availability handling and tests together. No save-data migration or new dependencies are needed; reverting the implementation restores fixed placement.
