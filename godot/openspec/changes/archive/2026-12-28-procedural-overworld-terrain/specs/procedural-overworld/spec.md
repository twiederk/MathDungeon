# Spec Delta

## ADDED Requirements

### Requirement: Procedurally generated terrain decorates the overworld
The overworld's static layout and dungeon entrances are now decorated with procedurally generated terrain (water, grass, hills, mountains) that varies per run based on a seed. The terrain is painted using Perlin noise and auto-blends at biome boundaries.

#### Scenario: Terrain generates on procedural run start
- **WHEN** the player starts a procedural run
- **THEN** the overworld terrain is procedurally generated
- **AND** dungeon entrances remain at their fixed locations
- **AND** the terrain does not interfere with player movement or entrance interaction

#### Scenario: Same seed produces consistent terrain
- **WHEN** starting two procedural runs with the same seed value
- **THEN** both runs generate identical overworld terrain layouts

#### Scenario: Different seed produces different terrain
- **WHEN** starting procedural runs with different seed values
- **THEN** each run's terrain layout is different
