# Spec Delta

## MODIFIED Requirements

### Requirement: Level configs are stable per run
The system SHALL generate a non-zero random seed once per dungeon floor and return a copy of the stored config on requests, so revisiting a level yields the same layout. Starting a new procedural run or resetting SHALL clear stored configs, set the level to 1 and spawn-at-end to false. On run start it SHALL create a dungeon plan with configs for every floor through the highest boss level; layouts and content SHALL be generated on demand.

#### Scenario: Revisit level
- **WHEN** a level config is requested twice
- **THEN** both have the same seed, and modifying one copy does not alter the stored one

#### Scenario: New run
- **WHEN** a procedural run starts
- **THEN** progression is reset and the level 1 config is returned

#### Scenario: Complete plan at run start
- **WHEN** a procedural run starts with the current boss catalog
- **THEN** the dungeon plan contains one config for each of floors 1 through 7
- **AND** each config has the corresponding level index and a non-zero seed
- **AND** no floor layout or content has been generated merely to create the plan

#### Scenario: No active dungeon
- **WHEN** a floor config is requested without an active dungeon
- **THEN** the request reports an error and returns no config

#### Scenario: Invalid floor index
- **WHEN** a floor config is requested below level 1 or above the active dungeon's final floor
- **THEN** the request reports an error and returns no config

#### Scenario: New run does not reuse the previous plan
- **WHEN** a new procedural run starts after a previous run
- **THEN** the old plan and its remembered enemy and item state are discarded
- **AND** a new plan is created
