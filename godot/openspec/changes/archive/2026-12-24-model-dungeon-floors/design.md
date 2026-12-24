# Design

## Context

See the proposal for motivation. `Dungeon` currently holds generated tiles, nodes, and stair positions for one floor. `DungeonGenerator` generates that floor; `ProceduralGameSession` owns lazily created `LevelConfig` values and per-level cleared-enemy and picked-up-item indices. Boss catalog levels determine the last floor. Boss quests are registered when their floor is generated.

## Goals / Non-Goals

**Goals:**
- Give a procedural run an explicit dungeon plan without generating all floor scenes.
- Keep current generation, quest visibility, progress, and reward semantics.

**Non-Goals:**
- Design a general overworld or multi-dungeon persistence system.
- Change quest ownership or visibility in this foundation; the agreed all-floor quest display is follow-up work.

## Decisions

### Separate the plan from generated floor data

Rename the existing generated `Dungeon` to `DungeonFloor` and `LevelConfig` to `FloorConfig`. Introduce a new `Dungeon` that holds the ordered floor configurations and per-floor enemy and item progress for one run. Its stored configs must not be mutable through returned copies.

Keeping all generated floor objects in the dungeon was rejected: they contain instantiated enemies and items and would require retaining or freeing scene nodes for unvisited floors. A plan containing only configuration data avoids this lifecycle problem.

### Split planning and floor generation

Rename the existing floor-generation responsibility to `DungeonFloorGenerator`; it retains the existing BSP, stairs, boss, enemy and item generation order. A `DungeonGenerator` creates the dungeon plan from the catalog-determined final floor and the existing size, split and seed policy. The session owns the current dungeon, and the world requests its config and generates only the visited floor. There is one shared configuration-creation policy, not separate copies in the session and planner.

The session delegates config lookup to the active dungeon. Requests without an active dungeon or for an index outside its plan report an error; no separate session config cache is maintained.

Eagerly generating layouts was rejected because it changes node lifetimes and consumes work before floors are visited. Eagerly creating only configs changes random draw timing; preserve reproducibility for each stored seed rather than claiming the same randomly chosen seeds as the old lazy implementation.

### Keep progress with its dungeon

Store level-indexed progress in each dungeon; the session delegates progress requests to its active dungeon and discards it on reset. Keep the existing achievement and quest registration paths. An untouched floor still has no registered boss quest; defeating and revisiting bosses must not duplicate quests or rewards. The current-floor objective and per-floor clear achievement remain unchanged. Quest ownership and pre-discovery are deliberately deferred rather than introducing a second source of quest truth.

## Risks / Trade-offs

- **Global random state affects generation** -> Create and store each non-zero floor seed once; verify a floor regenerated from its stored config has identical layout, enemies, and items and preserves defeated/picked-up state.
- **Renames affect scenes, scripts, and tests** -> Update references together and run focused generator, session, world and quest tests after each runnable phase.
- **Depth and boss behavior diverge** -> Obtain the plan depth from the existing boss catalog policy, retain the final-floor rules, and report a missing boss catalog rather than silently inventing a depth.
- **Invalid floor access** -> Reject missing-dungeon and out-of-range requests before generating or changing floors, with an explicit error.

## Migration Plan

First rename the floor model, configuration and floor generator together with their callers while keeping the game runnable. Then add dungeon planning and switch the session to create the full plan at run start, keeping floor generation lazy. There is no saved procedural-run data to migrate; rolling back the code restores the previous behavior for new runs.
