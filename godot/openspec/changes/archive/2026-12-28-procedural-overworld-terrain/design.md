# Design

## Context

The overworld already has a fixed structure with hardcoded dungeon entrances and manually placed static terrain. We're adding procedural terrain generation without changing the mechanical structure—entrances, spawn position, and player mechanics remain unchanged. The existing `overworld_tiles.tres` tileset supports terrain autotiling with five terrain types (Water, Grass, Swamp, Hills, Mountains). The procedural dungeon generation in `proc_gen_world.gd` already demonstrates the noise-based approach (FastNoiseLite + NoiseTexture2D) in MathDungeon, and PirateGame provides a proven reference implementation for multi-layer overworld terrain.

## Goals / Non-Goals

**Goals:**
- Add visually diverse, procedurally generated terrain to the overworld that varies per run
- Terrain is painted using Perlin noise with fixed thresholds for four terrain types
- Terrain automatically blends at biome boundaries using tileset autotiling
- The system is seeded so identical seeds produce identical terrain layouts
- Dungeon entrances and player mechanics remain unchanged (purely visual enhancement)

**Non-Goals:**
- Multi-layer architecture (single TileMapLayer with terrain autotiling)
- Terrain persistence across runs (regenerated each session)
- Decorative objects or trees (only terrain types: Water, Grass, Hills, Mountains)
- Changes to game mechanics, difficulty, or pacing
- Online/multiplayer features

## Decisions

### Decision 1: Single TileMapLayer with terrain autotiling (Option A)
**Choice:** Paint all four terrain types on a single TileMapLayer using `set_cells_terrain_connect()`.
**Rationale:** 
- MathDungeon's `overworld_tiles.tres` is designed as a unified tileset with transition textures (water_grass, grass_swamp, grass-hills, hills_mountains, grass_wood). It is not organized by layer like PirateGame's multi-layer setup.
- Terrain autotiling handles all border blending automatically—simpler than manual layer management.
- Single layer keeps memory footprint low and serialization straightforward.
**Alternative considered:** Multi-layer approach (separate WaterLayer, GrassLayer, etc.) would add visual depth but requires significant tileset reorganization and increased complexity that is not needed for a purely visual feature.

### Decision 2: Use same noise configuration as PirateGame dungeons
**Choice:** Add a NoiseTexture2D export variable to `Overworld.gd`, configured in the editor with FastNoiseLite parameters.
**Rationale:**
- PirateGame's reference implementation uses this pattern successfully and provides known, working parameters.
- Keeps noise logic consistent across the codebase (dungeons + overworld).
- Editor configuration allows designers to tune terrain appearance without code changes.
**Alternative considered:** Hardcode noise parameters in GDScript. This is simpler initially but reduces flexibility and breaks consistency with existing procedural systems.

### Decision 3: Use four terrain types only (Water, Grass, Hills, Mountains)
**Choice:** Ignore Swamp (ID 2) and Wood (ID 5) for the initial implementation; use only Water (ID 1), Grass (ID 0), Hills (ID 3), and Mountains (ID 4).
**Rationale:**
- Simpler noise distribution with four clear thresholds (0.0, 0.2, 0.4, 0.6).
- Covers the full visual spectrum (water → ground → elevated terrain → peaks).
- Swamp and Wood are transition zones or decorative; not essential for initial visual appeal.
**Alternative considered:** Use all five types. This adds complexity to the threshold logic and unclear differentiation for a grade-3 player audience.

### Decision 4: Generate terrain in `_ready()` before super()
**Choice:** Call `_generate_overworld_terrain()` early in the `Overworld._ready()` sequence, before `super._ready()`.
**Rationale:**
- Terrain must exist before the UI and player are set up.
- Avoids race conditions where the camera or player might render before terrain is ready.
- Keeps initialization order clear and predictable.
**Alternative considered:** Lazy generation on first frame. More complex state management; not necessary since terrain generation is fast.

## Risks / Trade-offs

| Risk | Mitigation |
|------|-----------|
| **Noise boundary artifacts** (sharp, unnatural terrain edges at high elevation thresholds) | Test terrain generation visually with multiple seeds before shipping. Thresholds (0.2, 0.4, 0.6) may be tuned in the editor. |
| **Terrain obscures dungeon entrances** | Entrances are placed at fixed tile positions hardcoded in `Locations` nodes. Terrain generation does not modify their positions or disable their interaction. Test that player can click/walk into all entrances regardless of terrain. |
| **Performance on large maps** | Terrain generation iterates over all tiles once. For typical overworld sizes (256×256 tiles), this is negligible. If the overworld grows significantly, consider caching or chunked generation. |
| **Seed conflicts** | Procedural runs may need explicit seed assignment if replayability becomes important. For now, seed is controlled by `GameSession`. |
| **Tileset autotiling limitations** | If terrain transitions look poor, the tileset may need additional transition sprites. This is a visual/asset concern, not a logic problem. |

## Open Questions

- Should terrain generation be exposed to the player as a "seed picker" in the UI, or remain automatic? (Deferred—current implementation auto-seeds from `GameSession` without player input.)
- Should previously visited overworld terrains be remembered across runs for consistency, or regenerated every time? (Deferred—current design regenerates each run, simplifying persistence.)
