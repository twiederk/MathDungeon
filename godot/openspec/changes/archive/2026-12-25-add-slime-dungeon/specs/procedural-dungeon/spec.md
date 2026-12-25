# Spec Delta

## ADDED Requirements

### Requirement: Procedural dungeon selection
At the start of a procedural run, the system SHALL create one goblin dungeon plan and one slime dungeon plan, store both in `dungeons[]`, and randomly select one as the active dungeon for the entire run. Floor layouts and content SHALL be generated on demand only for the active dungeon.

#### Scenario: Start a run
- **WHEN** a procedural run starts
- **THEN** `dungeons[]` contains one goblin and one slime dungeon plan
- **AND** one of those plans is selected as the active dungeon
- **AND** no floor layout or content has been generated merely to create the plans

#### Scenario: Navigate between floors
- **WHEN** the player moves between floors during a procedural run
- **THEN** the selected dungeon remains active
- **AND** its floor progress and quests remain associated with that dungeon

#### Scenario: Start another run
- **WHEN** a new procedural run starts
- **THEN** both old dungeon plans and their remembered progress are discarded
- **AND** two new plans are created and one is randomly selected

### Requirement: Slime dungeon enemy roster
The slime dungeon SHALL use existing slime enemies for ordinary encounters and its level-3 slime boss as the final boss. No goblin SHALL be generated in the slime dungeon.

#### Scenario: Slime encounter
- **WHEN** an ordinary enemy is generated in the slime dungeon
- **THEN** it is selected from the existing normal slime enemies

#### Scenario: Slime final floor
- **WHEN** floor 3 of the slime dungeon is generated
- **THEN** the slime boss occupies the final room and there are no down stairs

## MODIFIED Requirements

### Requirement: Level configs are stable per run
The system SHALL generate a non-zero random seed once per dungeon floor and return a copy of the stored config on requests, so revisiting a level yields the same layout. Starting a new procedural run or resetting SHALL clear stored configs, set the level to 1 and spawn-at-end to false. On run start it SHALL create a dungeon plan for each roster with configs for every floor through that roster's highest boss level; layouts and content SHALL be generated on demand for the selected dungeon.

#### Scenario: Revisit level
- **WHEN** a level config is requested twice
- **THEN** both have the same seed, and modifying one copy does not alter the stored one

#### Scenario: New run
- **WHEN** a procedural run starts
- **THEN** progression is reset and the selected dungeon's level 1 config is returned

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

### Requirement: Goblin Chief identity and placement
The Goblin-König SHALL use the `res://procedural/enemies/goblins/goblin_boss_3.png` sprite sheet, retain the Chief's combat statistics and hard overrides, and drop one guaranteed Schwert instead of an Eisschwert. Bosses SHALL NOT be included in random enemy selection. Bosses SHALL have German display names and spawn at their room centers.

#### Scenario: Chief and ordinary boss
- **WHEN** the goblin dungeon is generated
- **THEN** the Goblin-König appears only in its prepared room on floor 3
- **AND** ordinary Goblin Gladiator random selection remains available

#### Scenario: Room center is an entrance
- **WHEN** the prepared room center is an entrance
- **THEN** the Goblin-König is placed at the room center

#### Scenario: Chief reward
- **WHEN** the Goblin-König is defeated
- **THEN** exactly one Schwert is dropped

### Requirement: Goblin-only random encounter roster
The goblin dungeon SHALL use only goblins for ordinary random enemy encounters and SHALL provide at least one eligible goblin for every room tier at every effective dungeon level.

#### Scenario: Random encounter is a goblin
- **WHEN** ordinary random enemy generation places an enemy in a goblin dungeon room
- **THEN** the enemy is a goblin and not a slime or skeleton

#### Scenario: Every tier has an eligible goblin
- **WHEN** an ordinary goblin dungeon room is evaluated for random enemy placement at any effective dungeon level and room tier
- **THEN** the eligible enemy pool contains at least one goblin

### Requirement: Boss-driven dungeon depth
The highest level among a dungeon's cataloged BOSS enemies SHALL determine its final floor. The current goblin boss levels SHALL be 3, 5 and 7, making floor 7 the goblin dungeon's final floor. The slime dungeon's current highest boss level SHALL be 3.

#### Scenario: Catalog determines depth
- **WHEN** the highest cataloged boss level changes
- **THEN** that dungeon's final floor changes to that level without a hardcoded floor limit

#### Scenario: No boss in catalog
- **WHEN** generation cannot determine a final floor because the catalog contains no boss
- **THEN** generation reports an error instead of silently choosing a final floor

### Requirement: Goblin boss roster
The goblin catalog SHALL include the Goblin-König as a level-3 BOSS, two additional goblin BOSS enemies at levels 5 and 7, and a level-7 NORMAL goblin. Each new goblin SHALL use its own supplied sprite sheet, distinct from existing goblin sprite sheets. All other goblins SHALL remain NORMAL.

#### Scenario: Boss floors
- **WHEN** floors 3, 5 and 7 of the goblin dungeon are generated
- **THEN** each contains its corresponding boss

#### Scenario: Ordinary level-7 goblin
- **WHEN** a level-7 ordinary goblin enemy pool is built
- **THEN** it includes the level-7 normal goblin when its level is eligible

#### Scenario: New goblin appearance
- **WHEN** any of the three new goblins is instantiated
- **THEN** its animation uses its own supplied sprite sheet from `res://procedural/enemies/goblins`
