# Spec Delta

## MODIFIED Requirements

### Requirement: Fixed overworld and entrances
The procedural run SHALL start on a traversable overworld with a seed-selected grass start and, when suitable terrain is available at a Manhattan distance of at least five tiles from that start, one entrance for each of the goblin and slime dungeons. The two entrances SHALL be distinguishable to the player, with any player-visible text in German.

#### Scenario: Procedural run starts
- **WHEN** the player starts a procedural run with grass and eligible mountain and hills cells available
- **THEN** the player appears on a randomly selected grass cell
- **AND** the goblin entrance is on a mountain cell and the slime entrance is on a hills cell
- **AND** each entrance identifies its dungeon and can be reached

#### Scenario: Entrances are nearest to the start
- **WHEN** a dungeon entrance is placed
- **THEN** its cell has the minimum Manhattan distance from the initial player start among all cells of its required terrain at least five tiles away
- **AND** tied candidates are resolved consistently for the same terrain layout

#### Scenario: Minimum distance boundary
- **WHEN** a required terrain has cells four and five Manhattan tiles from the initial player start
- **THEN** the cell four tiles away is ineligible
- **AND** the cell five tiles away is eligible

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
- **THEN** the corresponding goblin or slime dungeon entrance is not created
- **AND** any dungeon with suitable terrain is placed normally

#### Scenario: Required terrain is too close to the start
- **WHEN** a dungeon's required terrain exists but has no cell at least five Manhattan tiles from the initial player start
- **THEN** that dungeon's entrance is not created
- **AND** any other dungeon with eligible terrain is placed normally

#### Scenario: Grass is absent
- **WHEN** no grass cells are available
- **THEN** the system reports an error
- **AND** no dungeon entrances are created and the game returns to the start menu
