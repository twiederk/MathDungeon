# Spec Delta

## ADDED Requirements

### Requirement: Procedurally generated terrain decorates the overworld
The overworld SHALL display seeded water, grass, hills and mountains across the configured world dimensions, with blended biome boundaries. The terrain SHALL retain the existing noise-based biome layout and SHALL NOT prevent player movement or entrance interaction.

#### Scenario: Terrain fills the configured bounds
- **WHEN** a procedural overworld is generated
- **THEN** terrain covers the configured world dimensions
- **AND** the fixed dungeon entrances remain usable

#### Scenario: Returning to the overworld during a run
- **WHEN** the player returns to the overworld from a dungeon
- **THEN** its biome layout matches the layout generated from that run's world seed
- **AND** the player can interact with the corresponding entrance after leaving and re-entering it

#### Scenario: Distinct seeds
- **WHEN** overworlds are generated using distinct seeds
- **THEN** their biome layouts can differ
