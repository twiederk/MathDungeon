# Proposal: Procedural Overworld Terrain Generation

## Why

The overworld is currently static, with manually placed dungeons and hand-crafted terrain. Procedural generation adds visual variety and replay value without requiring manual asset placement. This follows the successful pattern used in PirateGame, where noise-based terrain generation creates natural-looking landscapes.

## What Changes

- Overworld terrain is now procedurally generated from Perlin noise on each game load
- The same 4 terrain types are painted based on noise thresholds: Water (low), Grass (mid-low), Hills (mid-high), Mountains (high)
- Terrain autotiling blends biome transitions seamlessly using the existing `overworld_tiles.tres` tileset
- Dungeon entrances remain hardcoded in their existing locations
- All terrain data is regenerated each session (no persistence layer added)

## Capabilities

### New Capabilities

- `overworld-terrain-generation`: Procedurally generate overworld terrain using Perlin noise, painting water/grass/hills/mountains with automatic border blending

### Modified Capabilities

- `overworld`: The overworld now has procedurally generated terrain while keeping fixed dungeon entrances

## Impact

- **Code**: `world/overworld.gd` gains generation logic; uses same noise approach as `proc_gen_world.gd` (dungeons)
- **Scenes**: `world/overworld.tscn` adds NoiseTexture2D resource for editor configuration
- **Gameplay**: Visually richer overworld, same mechanical experience (dungeon locations unchanged)
- **No breaking changes**: existing game flow, player start position, and entrance mechanics are unaffected
