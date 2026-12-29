# Spec Delta

## MODIFIED Requirements

### Requirement: Procedurally generated terrain decorates the overworld
The overworld SHALL display seeded water, grass, hills and mountains across the configured world dimensions, with blended biome boundaries. The terrain SHALL retain the existing noise-based biome layout and SHALL NOT prevent player movement or entrance interaction.

#### Scenario: Terrain fills the configured bounds
- **WHEN** a procedural overworld is generated
- **THEN** terrain covers the configured world dimensions
- **AND** each placed dungeon entrance remains usable

#### Scenario: Returning to the overworld during a run
- **WHEN** the player returns to the overworld from a dungeon
- **THEN** its biome layout matches the layout generated from that run's world seed
- **AND** the player can interact with the corresponding entrance after leaving and re-entering it

#### Scenario: Distinct seeds
- **WHEN** overworlds are generated using distinct seeds
- **THEN** their biome layouts can differ

### Requirement: Fixed overworld and entrances
The procedural run SHALL start on a traversable overworld with a seed-selected grass start and, when suitable terrain is available, one entrance for each of the goblin and slime dungeons. The two entrances SHALL be distinguishable to the player, with any player-visible text in German.

#### Scenario: Procedural run starts
- **WHEN** the player starts a procedural run with grass, mountain and hills cells available
- **THEN** the player appears on a randomly selected grass cell
- **AND** the goblin entrance is on a mountain cell and the slime entrance is on a hills cell
- **AND** each entrance identifies its dungeon and can be reached

#### Scenario: Entrances are nearest to the start
- **WHEN** a dungeon entrance is placed
- **THEN** its cell has the minimum Manhattan distance from the initial player start among all cells of its required terrain
- **AND** tied candidates are resolved consistently for the same terrain layout

#### Scenario: Recreating the overworld
- **WHEN** the overworld is recreated with the same world seed and dimensions
- **THEN** the initial grass start and each available entrance occupy the same cells as before
- **AND** a player returning from a dungeon appears at that dungeon's entrance instead of the initial grass start

#### Scenario: An entrance overlaps the player on initial placement
- **WHEN** the player's initial position overlaps a placed entrance
- **THEN** the entrance retains its existing immediate activation behavior
- **AND** overlapping entrances use existing signal handling without a new priority rule

#### Scenario: A dungeon's required terrain is absent
- **WHEN** no mountain cells or no hills cells are available
- **THEN** the corresponding goblin or slime dungeon entrance is not placed or interactable
- **AND** any dungeon with suitable terrain is placed normally

#### Scenario: Grass is absent
- **WHEN** no grass cells are available
- **THEN** the system reports an error
- **AND** neither the player nor dungeon entrances are placed or interactable at default scene positions
