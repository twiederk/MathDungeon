# Design

## Context

The current implementation calls `tile_map_layer.get_used_rect()` to discover generation bounds, which only works if tiles already exist in the scene. For procedural generation on a fresh TileMapLayer, this returns an empty Rect2i and generation fails silently.

The PirateGame reference implementation uses explicit `width` and `height` exports (256×192) instead of dynamic discovery, which is the proven pattern for procedural generation in this project.

## Goals / Non-Goals

**Goals:**
- Fix terrain generation to work on empty TileMapLayers
- Provide editable dimension exports for future world-size experimentation
- Align with the project's established procedural generation pattern (PirateGame)

**Non-Goals:**
- Change terrain painting logic or noise configuration
- Modify dungeon entrance placement
- Add runtime dimension changes (dimensions are set at scene load)

## Decisions

**Add explicit @export dimensions instead of dynamic discovery**
- Rationale: Procedural generation requires knowing the full iteration space in advance. Dynamic discovery from existing tiles is unreliable. PirateGame already uses this pattern successfully.
- Alternative considered: Keep get_used_rect() but pre-populate the tilemap with empty tiles. Rejected: adds unnecessary initialization overhead and breaks the semantic meaning of an "empty" TileMapLayer.
- Implementation: Add `@export var width: int = 256` and `@export var height: int = 192` to Overworld class. Update `_generate_overworld_terrain()` loop bounds to use these instead of get_used_rect().

**Keep dimensions hardcoded in exports (not from config)**
- Rationale: Overworld size is a design constant. Making it exported allows editor-time tweaking without changing code, but it's not a runtime parameter.
- Alternative: Load from configuration file. Rejected: unnecessary complexity for a fixed dimension.

## Risks / Trade-offs

- **Risk**: Dimension mismatch with pre-placed dungeon entrances. Mitigation: Entrances are placed in Locations nodes at fixed world positions; they remain unchanged by this fix.
- **Trade-off**: Less flexibility than dynamic discovery. Accepted: procedural generation requires explicit bounds; dynamic discovery was not a feature, it was a workaround.
