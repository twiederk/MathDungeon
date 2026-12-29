# Design

## Context

The overworld currently classifies noise into overlapping arrays and applies four terrain-connect passes to a single TileMapLayer. Water covers every cell before higher terrain is applied. The tileset contains multiple terrain transitions in one terrain set, and WorldLevel uses the existing TileMapLayer's used rectangle for camera and border limits.

The current code defaults to 64 by 64 cells. The separate completed `fix-overworld-generation-bounds` change describes 256 by 192 and has an unsynced terrain requirement; reconcile those artifacts when syncing or archiving instead of changing dimensions in this work.

## Goals / Non-Goals

**Goals:**
- Reduce terrain-connection work using direct tile placement without changing noise classification.
- Ensure terrain position arrays contain only positions belonging to their final biome.
- Preserve the scene's usable bounds and comparable blended appearance.

**Non-Goals:**
- Guarantee identical atlas coordinates for every existing seed.
- Cache the scene, change dungeon transitions, or compare performance with a different game.

## Decisions

### Classify each position into one biome

The water, grass, hills and mountains arrays must be mutually exclusive and together cover the configured bounds. Preserve the existing thresholds: water at or below `WATER_LEVEL`, grass above `WATER_LEVEL` through `GRASS_LEVEL`, hills above `GRASS_LEVEL` through `HILLS_LEVEL`, and mountains above `HILLS_LEVEL`.

Prefer classifying positions directly into their final arrays before placement to avoid unnecessary placement work. Alternatively, remove positions covered by later biomes after placement, provided the resulting arrays still contain only their final-biome positions. Rendering underlays needed for transitions may overlap, but must not change the meaning of the terrain arrays.

### Directly place suitable tiles

Use `set_cell` for cells that can safely use a fixed tile, including suitable water cells. Keep or adapt terrain-connect placement where it is necessary for water-to-grass, grass-to-hills, and hills-to-mountains transitions. Select atlas sources and coordinates from the actual tileset; inspect tile metadata and verify transitions rather than assuming a water tile is interchangeable with every terrain-generated tile.

The tileset's uniform tiles have matching center and all eight peering terrains: water is source 0 at `(10, 1)`, grass is source 0 at `(9, 2)`, hills are source 2 at `(9, 2)`, and mountains are source 3 at `(9, 2)`. These are suitable for biome interiors; transition tiles have mixed peering metadata and need boundary-aware placement.

An all-direct approach is an alternative only if it preserves comparable transitions. Retaining all four existing terrain-connect passes avoids visual changes but does not address the requested refactor.

### Allow one or multiple layers

Choose one or multiple TileMapLayers as appropriate for placement and transitions. Either approach must preserve draw order, terrain coverage, collision behavior, and WorldLevel's border and camera bounds; adapt bounds calculation if no single layer covers the full world. Do not assume additional layers alone improve speed.

### Verify behavior and measure within this project

Exercise multiple fixed seeds and dimensions, including edges and biome boundaries. Check the biome layout against the existing noise thresholds, and inspect transitions and entrance interactions. Optional timing of the old and new MathDungeon implementations can guide the choice, but no particular speedup is promised without measurement and timing thresholds should not make GUT tests flaky.

## Risks / Trade-offs

- Directly placed tiles can alter terrain-neighbor matching or leave seams -> inspect representative transitions and map edges before selecting the approach.
- Separate layers can change bounds or rendering order -> derive bounds from full world coverage and verify scene behavior.
- Terrain solvers may choose different visual variants -> compare biome layout and blended appearance, not exact tile identity.

## Implementation Phases

1. Establish focused terrain behavior checks and identify suitable atlas tiles; keep the game runnable.
2. Refactor placement, verify the checks and scene behavior, and optionally compare MathDungeon timings.
