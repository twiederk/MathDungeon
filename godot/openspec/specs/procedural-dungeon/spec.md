# procedural-dungeon Specification

## Purpose
Describes the procedurally generated multi-level dungeon: level configuration and progression, binary-space-partition layout generation, enemy and item placement by tier, stairs navigation, and leaving the dungeon.

## Requirements

### Requirement: Level configuration growth
The system SHALL create level configs with a size starting at 39x22 for level 1, growing by 5x5 every 2 levels and capped at 120x120, and SHALL reject level indices below 1 with an error and no config. Splits SHALL be 3 by default, 4 when size is at least 49x32, and 5 when size is at least 100x80.

#### Scenario: First level
- **WHEN** the config for level 1 is requested
- **THEN** size is 39x22, splits is 3, and level is 1

#### Scenario: Growth
- **WHEN** the config for level 3 is requested
- **THEN** size is 44x27

#### Scenario: Invalid index
- **WHEN** level 0 is requested
- **THEN** null is returned

### Requirement: Level configs are stable per run
The system SHALL generate a non-zero random seed once per level index and return a copy of the stored config on later requests, so revisiting a level yields the same layout. Starting a new procedural run or resetting SHALL clear stored configs, set the level to 1 and spawn-at-end to false.

#### Scenario: Revisit level
- **WHEN** a level config is requested twice
- **THEN** both have the same seed, and modifying one copy does not alter the stored one

#### Scenario: New run
- **WHEN** a procedural run starts
- **THEN** progression is reset and the level 1 config is returned

### Requirement: Clear bonus
The system SHALL grant a location clear bonus based on splits: 500 for 3, 1000 for 4, 2000 for 5, with splits clamped to the range 3 to 5. The bonus SHALL be registered with the achievement manager for the dungeon id "dungeon_procedural".

#### Scenario: Four splits
- **WHEN** the bonus for 4 splits is requested
- **THEN** it is 1000

### Requirement: Room layout generation
The system SHALL partition the level area recursively into a number of splits (each split at a random 30%-70% point, horizontally if height >= width, else vertically), turn the final leaves into rooms whose floor is inset by one tile from the top-left, and connect sibling centers by corridors. All remaining cells within the level bounds (0..size inclusive) SHALL be walls. When the config seed is non-zero the generator SHALL be seeded with it, making the layout reproducible.

#### Scenario: Same seed
- **WHEN** a dungeon is generated twice from the same config
- **THEN** layouts are identical

#### Scenario: Room count
- **WHEN** splits is N
- **THEN** the dungeon has 2^(N+1) rooms (16 for 3 splits)

### Requirement: Start, end and entrances
The system SHALL use the center of the first room as start position (stairs up) and the center of the last room as end position (stairs down). Each room SHALL record entrance tiles: its floor tiles that border a floor tile outside the room.

#### Scenario: Stairs positions
- **WHEN** a dungeon is generated
- **THEN** stairs_up equals start and stairs_down equals end

### Requirement: Tiered content by room progress
The system SHALL assign rooms a tier by index/room-count: EASY up to 0.5, MEDIUM below 0.75, HARD from 0.75. Content SHALL only be placed in rooms other than the first and last. Content levels eligible per tier SHALL be: EASY level-1 and level, MEDIUM level only, HARD level and level+1.

#### Scenario: Start and end rooms empty
- **WHEN** a dungeon is generated
- **THEN** no enemies or items are placed in the first or last room

### Requirement: Enemy placement
The system SHALL spawn at most one enemy per eligible non-reserved room, with spawn chances of 80% (EASY), 70% (MEDIUM) and 70% (HARD), picking randomly from enemies whose level is eligible for the tier (dungeon level clamped to the highest enemy level), skipping rooms with an empty pool. The enemy SHALL be placed at the room's first entrance tile, or the room center if none. Enemies SHALL be tagged with the dungeon id and positioned in world space at tile*16 plus half a tile.

#### Scenario: Empty pool
- **WHEN** no catalog enemy matches the tier's eligible levels
- **THEN** no enemy is placed in that room

#### Scenario: Prepared room is reserved
- **WHEN** random enemies are generated on floor 3
- **THEN** no random enemy is placed in the prepared room

### Requirement: Item placement
The system SHALL spawn at most one item per eligible ordinary room with chances 35% (EASY), 30% (MEDIUM), 25% (HARD), picked randomly from catalog items (armor, weapons, healing potion) whose level is eligible for the tier or that are available on all dungeon levels, with the dungeon level clamped between 1 and the highest item level. Items SHALL be placed at the room center. The prepared room SHALL be excluded from this random placement.

#### Scenario: High dungeon level
- **WHEN** the dungeon level exceeds the highest item level
- **THEN** item selection uses the highest item level

#### Scenario: Prepared room is reserved
- **WHEN** random items are generated on floor 3
- **THEN** no random item is placed in the prepared room

### Requirement: Goblin Chief prepared room
On dungeon floor 3, the system SHALL reserve the largest HARD-tier room by floor-tile area, excluding the first and last rooms, and SHALL place one Goblin Chief in it. Ties SHALL use the earliest room in the original room order. The room's tier SHALL be calculated from its original index and total room count.

#### Scenario: Select a prepared room
- **WHEN** floor 3 is generated with eligible HARD-tier rooms
- **THEN** exactly one Goblin Chief is placed in the largest such room, excluding both stairs rooms
- **AND** an equal-area tie is resolved in original room order

#### Scenario: Other floors
- **WHEN** a floor other than floor 3 is generated
- **THEN** no Goblin Chief is placed

#### Scenario: No usable room
- **WHEN** floor 3 has no eligible HARD-tier room with a floor tile
- **THEN** generation reports an error and does not place the Goblin Chief

### Requirement: Goblin Chief identity and placement
The Goblin King SHALL replace the Goblin Chief, use the `res://procedural/enemies/goblins/goblin_king_red.png` sprite sheet, and retain the Chief's combat statistics and hard overrides. It SHALL drop one guaranteed Schwert instead of an Eisschwert. It SHALL NOT be included in random enemy selection. Its displayed name SHALL be Goblin-König. Its spawn SHALL be the room center.

#### Scenario: Chief and ordinary boss
- **WHEN** a dungeon is generated
- **THEN** the Goblin King appears only in its prepared room on floor 3
- **AND** ordinary Goblin Gladiator random selection remains available

#### Scenario: Room center is an entrance
- **WHEN** the prepared room center is an entrance
- **THEN** the King is placed at the room center

#### Scenario: Chief reward
- **WHEN** the Goblin King is defeated
- **THEN** exactly one Schwert is dropped

### Requirement: Prepared encounter regeneration
The system SHALL regenerate the selected room and chief position deterministically from the same non-zero level seed, and SHALL remember the chief's defeat using the existing per-run generated-enemy persistence.

#### Scenario: Return after defeating the chief
- **WHEN** the chief is defeated and the player leaves and returns to floor 3 in the same run
- **THEN** the same room is reserved and the chief does not respawn
- **AND** other generated content retains its own cleared or picked-up state

#### Scenario: Return before defeating the chief
- **WHEN** the player leaves floor 3 without defeating the chief and returns in the same run
- **THEN** the chief is present in the same prepared room and position

### Requirement: Dungeon rendering
The system SHALL draw walls as stone terrain and floor as sand terrain for levels below 4 and dirt terrain from level 4, and SHALL show the title "Ebene <n>" for the current procedural level.

#### Scenario: Level 4
- **WHEN** level 4 is loaded
- **THEN** floor uses the dirt terrain

### Requirement: Stairs navigation
The system SHALL place an up and a down staircase at the start and end positions and put the player on the up stairs, or on the down stairs when spawn-at-end is set. A staircase SHALL emit an activation only when the player body enters it and not while the player has just been placed on it, until the player has left it. Going down SHALL increment the level, clear spawn-at-end and reload the procedural world. Going up from a level above 1 SHALL decrement the level, set spawn-at-end and reload.

#### Scenario: Descend
- **WHEN** the player enters the down stairs on level 2
- **THEN** level 3 is generated/loaded and the player appears on its up stairs

#### Scenario: Arrive by stairs
- **WHEN** the player is placed on stairs
- **THEN** they do not trigger until the player leaves and re-enters

### Requirement: Leaving the dungeon
The system SHALL, when the up stairs on level 1 are activated, set the display state to NONE, stop the run, and load the name-entry dialog if the score is a highscore, otherwise the start menu.

#### Scenario: Exit without highscore
- **WHEN** up stairs on level 1 are used and the score is not a highscore
- **THEN** the start menu scene is loaded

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

### Requirement: Goblin-only random encounter roster
The procedural dungeon SHALL use only goblins for ordinary random enemy encounters and SHALL provide at least one eligible goblin for every room tier at every effective dungeon level.

#### Scenario: Random encounter is a goblin
- **WHEN** ordinary random enemy generation places an enemy in a procedural room
- **THEN** the enemy is a goblin and not a slime or skeleton

#### Scenario: Every tier has an eligible goblin
- **WHEN** an ordinary room is evaluated for random enemy placement at any effective dungeon level and room tier
- **THEN** the eligible enemy pool contains at least one goblin

### Requirement: Goblin variant roles and equipment
The roster SHALL include distinct melee goblin variants at levels 1 through 6, with German display names and role-specific visible equipment.

#### Scenario: Scout variant
- **WHEN** the level-1 Scout is generated
- **THEN** it is displayed as Goblin-Späher and carries a Messer without armor

#### Scenario: Soldier variant
- **WHEN** the level-2 Soldier is generated
- **THEN** it is displayed as Goblin-Soldat and carries a Dolch without armor

#### Scenario: Guard variant
- **WHEN** the level-3 Guard is generated
- **THEN** it is displayed as Goblin-Wache and carries a Speer with Polsterrüstung

#### Scenario: Gladiator variant
- **WHEN** the level-4 Gladiator is generated
- **THEN** it is displayed as Goblin Gladiator and carries a Schwert with Plattenrüstung and a Schild

#### Scenario: Raider variant
- **WHEN** the level-5 Raider is generated
- **THEN** it is displayed as Goblin-Räuber and carries a Schwert with Kettenrüstung

#### Scenario: Warlord variant
- **WHEN** the level-6 Warlord is generated
- **THEN** it is displayed as Goblin-Kriegsherr and carries an Eisschwert with Kettenrüstung

### Requirement: Goblin equipment drops
New goblin variants SHALL roll available weapon and armor drops independently, with probabilities that taper for higher-value equipment. The Guard's spear is visual only and SHALL NOT be dropped.

#### Scenario: Scout drop
- **WHEN** a Scout is defeated
- **THEN** its Messer has a 50% drop chance

#### Scenario: Guard drop
- **WHEN** a Guard is defeated
- **THEN** its Polsterrüstung has a 20% drop chance
- **AND** it drops no weapon

#### Scenario: Raider drops
- **WHEN** a Raider is defeated
- **THEN** its Schwert has a 30% drop chance and its Kettenrüstung has a 20% drop chance

#### Scenario: Warlord drops
- **WHEN** a Warlord is defeated
- **THEN** its Eisschwert has a 20% drop chance and its Kettenrüstung has a 10% drop chance

#### Scenario: Independent equipment rolls
- **WHEN** both equipment drop rolls for a goblin succeed
- **THEN** both items are dropped
