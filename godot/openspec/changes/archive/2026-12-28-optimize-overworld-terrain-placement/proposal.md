# Proposal

## Why

Overworld terrain generation makes repeated terrain-connection passes and slows scene loading and tests. Refactoring tile placement offers a way to reduce that work while retaining the current biome layout and blended appearance.

## What Changes

- Replace suitable terrain-connection work with direct `set_cell` placement, retaining terrain connections where needed for blended biome boundaries.
- Keep terrain position arrays mutually exclusive so each position belongs only to its final biome, preferably by classifying it before tile placement.
- Allow one or multiple TileMapLayers as appropriate for the refactored terrain.
- Preserve the current noise thresholds, configurable dimensions, seeded biome layout, and overworld interactions.
- Compare or time alternative implementations within MathDungeon if useful; do not benchmark against another game.
- Add focused coverage for generated terrain and existing scene behavior.

Out of scope: retaining the overworld scene between dungeon visits, changing world dimensions or noise settings, redesigning dungeon entrances, and exact tile-for-tile visual matching.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-overworld`: Specify the existing seeded procedural terrain behavior and its blended biome boundaries, which the refactor must preserve.

## Impact

- Overworld terrain generation, its TileMapLayer configurations or tileset if needed, and related GUT tests.
- No new dependencies or player-visible text.
