# Spec Delta

## MODIFIED Requirements

### Requirement: Procedurally generated terrain decorates the overworld
The overworld's static layout and dungeon entrances are now decorated with procedurally generated terrain (water, grass, hills, mountains) that varies per run based on a seed. The terrain is painted using Perlin noise and auto-blends at biome boundaries. World dimensions are fixed at 256×192 tiles and explicitly declared as editable exports.

#### Scenario: Terrain generates on procedural run start
- **WHEN** the player starts a procedural run
- **THEN** the overworld terrain is procedurally generated across all 256×192 tiles
- **AND** dungeon entrances remain at their fixed locations
- **AND** the terrain does not interfere with player movement or entrance interaction

#### Scenario: World dimensions are configurable via exports
- **WHEN** the developer opens the Overworld scene in the editor
- **THEN** `width` (256) and `height` (192) are visible and editable @export properties
- **AND** changing these values affects terrain generation bounds on the next run

#### Scenario: Same seed produces consistent terrain
- **WHEN** starting two procedural runs with the same seed value
- **THEN** both runs generate identical overworld terrain layouts across the full world dimensions

#### Scenario: Different seed produces different terrain
- **WHEN** starting procedural runs with different seed values
- **THEN** each run's terrain layout is different
