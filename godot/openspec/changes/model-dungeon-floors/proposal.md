# Proposal

## Why

The current `Dungeon` represents only one generated floor, leaving no explicit model for a dungeon as a whole. A dungeon-level plan is a small first step toward eventually placing distinct dungeon entrances in a larger world.

## What Changes

- Introduce a `Dungeon` containing an ordered configuration for each floor, created at the start of the procedural run.
- Keep cleared enemies and picked-up items with their dungeon.
- Rename the existing generated-floor model to `DungeonFloor` and `LevelConfig` to `FloorConfig`, updating their callers and tests.
- Separate dungeon planning from on-demand floor generation: `DungeonGenerator` creates the dungeon plan and `DungeonFloorGenerator` generates a floor using the existing enemy and item generators.
- Preserve current floor generation, revisits, stairs, boss placement, scoring, and quest visibility.
- Require an active dungeon and a floor index within its plan when accessing floor configs.

## Capabilities

### New Capabilities

- None.

### Modified Capabilities

- `procedural-dungeon`: Create a complete, stable floor-configuration plan at the start of a procedural run while continuing to generate floors on demand.

## Impact

- Procedural models and generators, procedural session and world integration, and their GUT tests.
- Internal class names and generator APIs change; there are no intended changes to player-visible text or scoring.
- Out of scope: overworld and entrances, multiple playable dungeons, dungeon-owned quest definitions, all-floor quest visibility, and persistent dungeon progress across runs. A follow-up change will address the agreed all-floor and boss quest presentation.
