# Proposal

## Why

The procedural terrain generation relies on `tile_map_layer.get_used_rect()` to determine world bounds, but this only returns tiles that already exist in the scene. With an empty TileMapLayer (the correct starting state for procedural generation), `get_used_rect()` returns an empty Rect2i, causing the generation loop to never execute—terrain silently fails to generate. This is a critical bug that breaks procedural runs. The PirateGame reference implementation uses explicit `width` and `height` exports instead, which is the proven pattern.

## What Changes

- Replace `tile_map_layer.get_used_rect()` with explicit `@export var width: int = 256` and `@export var height: int = 192`
- Update `_generate_overworld_terrain()` to iterate directly over these dimensions instead of discovering bounds dynamically
- Terrain generation will now work correctly when the TileMapLayer starts empty

## Capabilities

### Modified Capabilities
- `procedural-overworld`: Update the terrain generation implementation to use explicit world dimensions instead of relying on existing tile data

## Impact

- Affects: `world/overworld.gd` (_generate_overworld_terrain method)
- Fixes: Procedural terrain generation on fresh overworld runs
- No breaking changes to existing code or interfaces
