## ADDED Requirements

### Requirement: Cleared enemies stay gone
The system SHALL remember, for each procedural level of the current run, which of the level's generated enemies were defeated. When that level is entered again, the remembered enemies SHALL NOT be placed. Enemies that were not defeated SHALL be placed again as generated.

#### Scenario: Return to a level after defeating an enemy
- **WHEN** the player defeats an enemy on level 1, takes the stairs down and then the stairs up again
- **THEN** level 1 has the same layout as before and the defeated enemy is not there
- **AND** all other enemies of level 1 are still there

#### Scenario: First visit
- **WHEN** a level is entered for the first time
- **THEN** all generated enemies are placed

### Requirement: Picked-up items stay gone
The system SHALL remember, for each procedural level of the current run, which of the level's generated items were picked up. When that level is entered again, the remembered items SHALL NOT be placed. An item that stays on the floor (for example a healing potion the player could not take) SHALL NOT be remembered.

#### Scenario: Return to a level after picking up an item
- **WHEN** the player picks up an item on level 1, takes the stairs down and then the stairs up again
- **THEN** the picked-up item is not there and the remaining items of level 1 are

#### Scenario: Potion not taken
- **WHEN** the player walks over a healing potion with a full inventory so that it is not taken
- **THEN** the potion is placed again when the level is re-entered

### Requirement: Loot drops are not remembered
The system SHALL NOT remember items dropped by defeated enemies; they exist only while the player stays on the level.

#### Scenario: Leave without picking up loot
- **WHEN** an enemy drops an item, the player leaves the level without picking it up and returns
- **THEN** the dropped item is not there

### Requirement: Cleared state lasts for the run
The system SHALL keep the remembered enemies and items only for the current procedural run. Starting a new procedural run or resetting the game session SHALL forget all of them.

#### Scenario: New run
- **WHEN** the player finished a run after defeating enemies and starts a new procedural run
- **THEN** every level of the new run places all of its generated enemies and items
