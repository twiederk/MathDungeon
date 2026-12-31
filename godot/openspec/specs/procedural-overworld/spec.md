# Procedural Overworld Specification

## Purpose

Provide a shared overworld where players choose and revisit procedural dungeons during one run.

## Requirements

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

#### Scenario: Terrain generates on procedural run start
- **WHEN** the player starts a procedural run
- **THEN** the overworld terrain is procedurally generated across the configured world dimensions
- **AND** available dungeon entrances are placed on their required terrain
- **AND** the terrain does not interfere with player movement or entrance interaction

#### Scenario: World dimensions are configurable via exports
- **WHEN** the developer opens the Overworld scene in the editor
- **THEN** `width` and `height` are visible and editable @export properties
- **AND** changing these values affects terrain generation bounds on the next run

#### Scenario: Same seed produces consistent terrain
- **WHEN** starting two procedural runs with the same seed value
- **THEN** both runs generate identical overworld terrain layouts across the full world dimensions

#### Scenario: Different seed produces different terrain
- **WHEN** starting procedural runs with different seed values
- **THEN** each run's terrain layout is different

### Requirement: Fixed overworld and entrances
The procedural run SHALL start on a traversable overworld with a seed-selected grass start and, when eligible terrain is available, one entrance for each of the goblin and slime dungeons. Each entrance SHALL be at least five Manhattan tiles from the initial start and every other entrance. The two entrances SHALL be distinguishable to the player, with any player-visible text in German.

#### Scenario: Procedural run starts
- **WHEN** the player starts a procedural run with grass and eligible mountain and hills cells available in placement order
- **THEN** the player appears on a randomly selected grass cell
- **AND** the goblin entrance is on a mountain cell and the slime entrance is on a hills cell
- **AND** each entrance identifies its dungeon and can be reached

#### Scenario: Entrances are nearest to the start
- **WHEN** a dungeon entrance is placed
- **THEN** its cell has the minimum Manhattan distance from the initial player start among all cells of its required terrain at least five tiles from the start and every already placed entrance
- **AND** tied candidates are resolved consistently for the same terrain layout

#### Scenario: Minimum distance from the start
- **WHEN** a required terrain has cells four and five Manhattan tiles from the initial player start
- **THEN** the cell four tiles away is ineligible
- **AND** the cell five tiles away is eligible

#### Scenario: Minimum distance between entrances
- **WHEN** a dungeon is placed after another entrance and its required terrain has cells four and five Manhattan tiles from that entrance
- **THEN** the cell four tiles away is ineligible
- **AND** the cell five tiles away is eligible if it also satisfies the minimum distance from the start and every other placed entrance

#### Scenario: Placement order
- **WHEN** both dungeon entrances are considered
- **THEN** the goblin entrance is considered before the slime entrance
- **AND** the slime entrance is selected from cells that satisfy the distance rules relative to the start and the placed goblin entrance, if any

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

#### Scenario: Required terrain has no eligible cell
- **WHEN** a dungeon's required terrain exists but has no cell at least five Manhattan tiles from both the initial player start and every already placed entrance
- **THEN** that dungeon's entrance is not created
- **AND** subsequent dungeons are considered normally using the entrances already placed

#### Scenario: Grass is absent
- **WHEN** no grass cells are available
- **THEN** the system reports an error
- **AND** no dungeon entrances are created and the game returns to the start menu

### Requirement: Entering a dungeon
Walking into an entrance SHALL select its corresponding dungeon and enter its first floor. Entering SHALL preserve the current run's character, score, timer, and previously recorded dungeon progress.

#### Scenario: Choose the slime dungeon
- **WHEN** the player walks into the slime entrance
- **THEN** the first floor of the slime dungeon loads
- **AND** goblin dungeon progress is unchanged

#### Scenario: Choose the goblin dungeon
- **WHEN** the player walks into the goblin entrance
- **THEN** the first floor of the goblin dungeon loads

### Requirement: Returning from a dungeon
Leaving the first floor by its up stairs SHALL return the player to the corresponding overworld entrance without ending the run. The entrance SHALL not activate again until the player has left it and re-entered.

#### Scenario: Return and move away
- **WHEN** the player exits a dungeon to the overworld
- **THEN** the player appears at its entrance and the run continues
- **AND** the entrance does not immediately reopen the dungeon

#### Scenario: Re-enter
- **WHEN** the player moves away from the arrival entrance and walks into it again
- **THEN** its dungeon opens on its first floor with its recorded progress intact

### Requirement: Finish the run
The player SHALL be able to finish the run using the existing pause-menu exit.

#### Scenario: Finish from the overworld
- **WHEN** the player selects "Spiel beenden" in the overworld pause menu
- **THEN** the existing highscore or start-screen flow is used
