# Spec Delta

## Purpose

Procedurally generates natural-looking overworld terrain using Perlin noise, painting water, grass, hills, and mountains with automatic border blending.

## ADDED Requirements

### Requirement: Terrain layers are painted based on noise values
The system SHALL paint each tile with a terrain type (Grass, Water, Hills, or Mountains) based on a Perlin noise value at that position, using fixed thresholds. Terrain IDs: Grass=0, Water=1, Hills=3, Mountains=4.

#### Scenario: Noise below water threshold
- **WHEN** noise value is 0.0 or below
- **THEN** tile is painted with Water terrain

#### Scenario: Noise between grass and hills threshold
- **WHEN** noise value is between 0.2 and 0.4
- **THEN** tile is painted with Grass terrain

#### Scenario: Noise between hills and mountains threshold
- **WHEN** noise value is between 0.4 and 0.6
- **THEN** tile is painted with Hills terrain

#### Scenario: Noise above mountains threshold
- **WHEN** noise value is 0.6 or above
- **THEN** tile is painted with Mountains terrain

### Requirement: Terrain is auto-blended at boundaries
The system SHALL automatically blend terrain tile borders where different terrain types meet, using the tileset's terrain autotiling system.

#### Scenario: Water and grass boundary
- **WHEN** adjacent tiles contain Water and Grass terrains
- **THEN** border tiles display smooth transition visuals

#### Scenario: Hills and mountains boundary
- **WHEN** adjacent tiles contain Hills and Mountains terrains
- **THEN** border tiles display smooth transition visuals

### Requirement: Terrain generation is seeded
The system SHALL use a seeded random number generator so the same seed produces identical terrain.

#### Scenario: Same seed produces consistent map
- **WHEN** generating terrain with seed=12345
- **AND** generating terrain again with seed=12345
- **THEN** both maps have identical terrain layout

#### Scenario: Different seed produces different map
- **WHEN** generating terrain with seed=12345
- **AND** generating terrain with seed=54321
- **THEN** maps have different terrain layouts

### Requirement: Generation covers the full overworld
The system SHALL generate terrain for all tiles in the overworld bounds without gaps or uninitialized areas.

#### Scenario: Full map coverage
- **WHEN** terrain generation completes
- **THEN** all tiles within overworld bounds have an assigned terrain type
