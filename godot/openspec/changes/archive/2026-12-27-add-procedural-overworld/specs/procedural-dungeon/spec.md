# Procedural Dungeon Spec Delta

## MODIFIED Requirements

### Requirement: Procedural dungeon selection
At the start of a procedural run, the system SHALL create one goblin dungeon plan and one slime dungeon plan, store both in `dungeons[]`, and select the active dungeon when the player enters its overworld entrance. Floor layouts and content SHALL be generated on demand only for the active dungeon.

#### Scenario: Start a run
- **WHEN** a procedural run starts
- **THEN** `dungeons[]` contains one goblin and one slime dungeon plan
- **AND** no dungeon is active until an entrance is entered
- **AND** no floor layout or content has been generated merely to create the plans

#### Scenario: Navigate between floors
- **WHEN** the player moves between floors during a procedural run
- **THEN** the selected dungeon remains active
- **AND** its floor progress and quests remain associated with that dungeon

#### Scenario: Switch dungeons
- **WHEN** the player leaves one dungeon and enters the other dungeon's entrance
- **THEN** the other dungeon becomes active
- **AND** the first dungeon retains its own progress for the run

#### Scenario: Start another run
- **WHEN** a new procedural run starts
- **THEN** both old dungeon plans and their remembered progress are discarded
- **AND** two new plans are created

### Requirement: Level configs are stable per run
The system SHALL generate a non-zero random seed once per dungeon floor and return a copy of the stored config on requests, so revisiting a level yields the same layout. Starting a new procedural run or resetting SHALL clear stored configs, set the level to 1 and spawn-at-end to false. On run start it SHALL create a dungeon plan for each roster with configs for every floor through that roster's highest boss level; layouts and content SHALL be generated on demand for the selected dungeon.

#### Scenario: Revisit level
- **WHEN** a level config is requested twice
- **THEN** both have the same seed, and modifying one copy does not alter the stored one

#### Scenario: New run
- **WHEN** a procedural run starts
- **THEN** progression is reset and both new dungeon plans are available on the overworld

#### Scenario: Complete plan at run start
- **WHEN** a procedural run starts with the current boss catalogs
- **THEN** the goblin plan contains one config for each of floors 1 through 7 and the slime plan contains one config for each of floors 1 through 3
- **AND** each config has the corresponding level index and a non-zero seed
- **AND** no floor layout or content has been generated merely to create the plans

#### Scenario: No active dungeon
- **WHEN** a floor config is requested without an active dungeon
- **THEN** the request reports an error and returns no config

#### Scenario: Invalid floor index
- **WHEN** a floor config is requested below level 1 or above the active dungeon's final floor
- **THEN** the request reports an error and returns no config

#### Scenario: New run does not reuse the previous plan
- **WHEN** a new procedural run starts after a previous run
- **THEN** the old plans and their remembered enemy and item state are discarded
- **AND** new plans are created

### Requirement: Leaving the dungeon
The system SHALL, when the up stairs on level 1 are activated, return the player to the corresponding overworld entrance without ending the run.

#### Scenario: Exit without highscore
- **WHEN** up stairs on level 1 are used and the score is not a highscore
- **THEN** the overworld is loaded at that dungeon's entrance
- **AND** the score and run remain active
