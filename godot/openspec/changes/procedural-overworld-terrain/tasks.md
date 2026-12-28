# Tasks

## 1. Setup and Configuration

- [ ] 1.1 Add NoiseTexture2D export variable to Overworld.gd and configure it in overworld.tscn with FastNoiseLite parameters matching PirateGame (verify: the editor shows noise_texture export variable in the inspector and the scene has a NoiseTexture2D subresource assigned)
- [ ] 1.2 Add terrain level constants to Overworld.gd (WATER_LEVEL, GRASS_LEVEL, HILLS_LEVEL, MOUNTAINS_LEVEL) and tileset constant OVERWORLD_TILESET_ID = 0 (verify: constants are defined and grep shows their values in the file)

## 2. Terrain Generation Logic

- [ ] 2.1 Implement `_generate_overworld_terrain()` method that iterates over tile positions and reads noise values, then classify each tile by terrain threshold and store in terrain arrays (verify: GUT test checks that tiles below WATER_LEVEL are stored in water array, tiles between WATER_LEVEL and GRASS_LEVEL are stored in grass array, etc.)
- [ ] 2.2 Implement `_place_terrain()` method that calls `tile_map_layer.set_cells_terrain_connect()` for each terrain array to paint tiles with terrain autotiling (verify: GUT test loads the generated terrain in the editor and visually confirms terrain types are painted and borders blend smoothly)

## 3. Integration and Seeding

- [ ] 3.1 Add seed handling: extract seed from GameSession in _ready() before calling _generate_overworld_terrain(), call noise.seed = seed_value to ensure seeded generation (verify: GUT test confirms that identical seeds produce identical tile layouts, different seeds produce different layouts)
- [ ] 3.2 Call _generate_overworld_terrain() in Overworld._ready() before super._ready() so terrain exists before UI and player initialization (verify: run the procedural run from start screen, confirm overworld appears with generated terrain and player can reach both dungeon entrances)

## 4. Verification and Polish

- [ ] 4.1 Manual test: play a full procedural run start to finish (overworld → dungeon → return → finish) and verify terrain does not block player movement, entrances are reachable and functional, terrain is visually coherent (verify: take a screenshot showing terrain with both entrances visible and playable)
- [ ] 4.2 Manual test: generate two runs with identical seeds and compare overworld terrains visually side-by-side to confirm reproducibility (verify: document seed values used and confirm terrain layouts match)
- [ ] 4.3 Clean up: remove any debug logging, verify the game builds and runs without errors or warnings (verify: run godot.exe and confirm Overworld scene loads, procedural run starts successfully with no errors in the console)

## Workflow follow-up

- Archive the change after all tasks are complete and testing is verified.
