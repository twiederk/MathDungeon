# Procedural Overworld Specification

## Purpose

Provide a shared overworld where players choose and revisit procedural dungeons during one run.

## Requirements

### Requirement: Procedurally generated terrain decorates the overworld
The overworld's static layout and dungeon entrances are now decorated with procedurally generated terrain (water, grass, hills, mountains) that varies per run based on a seed. The terrain is painted using Perlin noise and auto-blends at biome boundaries. World dimensions are fixed at 256×192 tiles and explicitly declared as editable exports.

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

### Requirement: Fixed overworld and entrances
The procedural run SHALL start on a hand-built, traversable overworld containing exactly one fixed goblin dungeon entrance and one fixed slime dungeon entrance. The two entrances SHALL be distinguishable to the player, with any player-visible text in German.

#### Scenario: Procedural run starts
- **WHEN** the player starts a procedural run
- **THEN** the player appears on the overworld and can reach both entrances
- **AND** each entrance identifies its dungeon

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
