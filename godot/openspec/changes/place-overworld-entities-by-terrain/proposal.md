# Proposal

## Why

The overworld's player start and dungeon entrances currently use fixed positions unrelated to the generated terrain. Placing them from classified terrain cells makes their locations reflect each run's world.

## What Changes

- Choose the initial player start randomly from grass cells using the world seed, and retain every classified terrain array on the overworld instance.
- Place the goblin entrance on the closest mountain cell and the slime entrance on the closest hills cell, using Manhattan distance from the initial player start.
- Remove the two prepared entrance nodes from the overworld scene and dynamically create available entrances under its `Locations` node.
- Keep positions stable when the overworld is recreated; returning players still arrive at their dungeon's entrance.
- Skip an entrance whose required terrain is absent. Report an error and do not place the player or dungeons when grass is absent.
- Extract the no-active-dungeon decision into a meaningfully named method.

Out of scope: terrain generation rules, pathfinding or reachability guarantees, new dungeons, and new player-visible text.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-overworld`: Replace fixed start and entrance positions with seeded, terrain-based placement and define missing-terrain behavior.

## Impact

- `world/overworld.gd`, `world/overworld.tscn`, and GUT tests in `test/test_ProceduralOverworld.gd`.
- Existing dungeon entrance identity, German labels, entry and return behavior remain in use.
- The main overworld spec inherited fixed-entrance and 256×192 assumptions from the archived `fix-overworld-generation-bounds` change. This delta reconciles those scenarios with generated placement and configurable bounds.
