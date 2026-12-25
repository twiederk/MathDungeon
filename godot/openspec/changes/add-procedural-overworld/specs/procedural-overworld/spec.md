# Procedural Overworld Spec Delta

## Purpose

Provide a shared overworld where players choose and revisit procedural dungeons during one run.

## ADDED Requirements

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
The player SHALL be able to finish the run using the existing pause-menu exit, and a timed run SHALL still finish when its timer expires.

#### Scenario: Finish from the overworld
- **WHEN** the player selects "Spiel beenden" in the overworld pause menu
- **THEN** the existing highscore or start-screen flow is used

#### Scenario: Timer expires on the overworld
- **WHEN** a timed run's timer expires on the overworld
- **THEN** the existing timed-run ending flow is used
