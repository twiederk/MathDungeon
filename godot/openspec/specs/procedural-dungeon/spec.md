# procedural-dungeon Specification

## Purpose
Describes the procedurally generated multi-level dungeon: level configuration and progression, binary-space-partition layout generation, enemy and item placement by tier, stairs navigation, and leaving the dungeon.

## Requirements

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

### Requirement: Slime dungeon enemy roster
The slime dungeon SHALL use existing slime enemies for ordinary encounters and its level-3 slime boss as the final boss. No goblin SHALL be generated in the slime dungeon.

#### Scenario: Slime encounter
- **WHEN** an ordinary enemy is generated in the slime dungeon
- **THEN** it is selected from the existing normal slime enemies

#### Scenario: Slime final floor
- **WHEN** floor 3 of the slime dungeon is generated
- **THEN** the slime boss occupies the final room and there are no down stairs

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
The system SHALL generate a non-zero random seed once per dungeon floor and return a copy of the stored config on requests, so revisiting a level yields the same layout. Starting a new procedural run or resetting SHALL clear stored configs, set the level to 1 and spawn-at-end to false. On run start it SHALL create a dungeon plan for each roster with configs for every floor through that roster's highest boss level; layouts and content SHALL be generated on demand for the selected dungeon.

#### Scenario: Revisit level
- **WHEN** a level config is requested twice
- **THEN** both have the same seed, and modifying one copy does not alter the stored one

#### Scenario: New run
- **WHEN** a procedural run starts
- **THEN** progression is reset, both dungeon plans are created, and no dungeon is selected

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
The system SHALL use the center of the first room as start position (stairs up) and the center of the last room as end position. The end position SHALL have stairs down except on the final floor, where it is the boss position. Each room SHALL record entrance tiles: its floor tiles that border a floor tile outside the room.

#### Scenario: Stairs positions
- **WHEN** a non-final dungeon floor is generated
- **THEN** stairs_up equals start and stairs_down equals end

#### Scenario: Final floor end
- **WHEN** the final floor is generated
- **THEN** its boss is at end and no down stairs are placed

### Requirement: Tiered content by room progress
The system SHALL assign rooms a tier by index/room-count: EASY up to 0.5, MEDIUM below 0.75, HARD from 0.75. Ordinary content SHALL only be placed in rooms other than the first and last. Content levels eligible per tier SHALL be: EASY level-1 and level, MEDIUM level only, HARD level and level+1.

#### Scenario: Start and end rooms empty
- **WHEN** a dungeon is generated
- **THEN** no ordinary enemies or items are placed in the first or last room
- **AND** the final floor's last room contains its boss

### Requirement: Enemy placement
The system SHALL spawn at most one ordinary enemy per eligible non-reserved room, with spawn chances of 80% (EASY), 70% (MEDIUM) and 70% (HARD), picking randomly from NORMAL enemies whose level is eligible for the tier (dungeon level clamped to the highest NORMAL enemy level), skipping rooms with an empty pool. The enemy SHALL be placed at the room's first entrance tile, or the room center if none. Enemies SHALL be tagged with the dungeon id and positioned in world space at tile*16 plus half a tile.

#### Scenario: Empty pool
- **WHEN** no NORMAL catalog enemy matches the tier's eligible levels
- **THEN** no enemy is placed in that room

#### Scenario: Prepared room is reserved
- **WHEN** random enemies are generated on a boss floor
- **THEN** no random enemy is placed in the boss room

#### Scenario: Boss is excluded from random pools
- **WHEN** an ordinary enemy pool is built
- **THEN** no BOSS enemy is eligible

### Requirement: Item placement
The system SHALL spawn at most one item per eligible ordinary room with chances 35% (EASY), 30% (MEDIUM), 25% (HARD), picked randomly from catalog items (armor, weapons, healing potion) whose level is eligible for the tier or that are available on all dungeon levels, with the dungeon level clamped between 1 and the highest item level. Items SHALL be placed at the room center. Boss rooms SHALL be excluded from this random placement.

#### Scenario: High dungeon level
- **WHEN** the dungeon level exceeds the highest item level
- **THEN** item selection uses the highest item level

#### Scenario: Prepared room is reserved
- **WHEN** random items are generated on a boss floor
- **THEN** no random item is placed in the boss room

### Requirement: Goblin Chief prepared room
For each non-final floor with a matching boss, the system SHALL reserve the largest HARD-tier room by floor-tile area, excluding the first and last rooms, and SHALL place the matching boss in it. Ties SHALL use the earliest room in the original room order. The room's tier SHALL be calculated from its original index and total room count. The final floor SHALL instead reserve its last room for its boss.

#### Scenario: Select a prepared room
- **WHEN** a non-final boss floor is generated with eligible HARD-tier rooms
- **THEN** its boss is placed in the largest such room, excluding both stairs rooms
- **AND** an equal-area tie is resolved in original room order

#### Scenario: Other floors
- **WHEN** a floor with no matching boss is generated
- **THEN** no boss room is reserved

#### Scenario: No usable room
- **WHEN** a non-final boss floor has no eligible HARD-tier room with a floor tile
- **THEN** generation reports an error and does not place its boss

#### Scenario: Final boss room
- **WHEN** the highest boss floor is generated
- **THEN** its last room is reserved for its boss instead of down stairs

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

### Requirement: Prepared encounter regeneration
The system SHALL regenerate each selected boss room and boss position deterministically from the same non-zero level seed, and SHALL remember each boss's defeat using the existing per-run generated-enemy persistence.

#### Scenario: Return after defeating the chief
- **WHEN** a boss is defeated and the player leaves and returns to its floor in the same run
- **THEN** the same room is reserved and the boss does not respawn
- **AND** other generated content retains its own cleared or picked-up state

#### Scenario: Return before defeating the chief
- **WHEN** the player leaves a boss floor without defeating its boss and returns in the same run
- **THEN** the boss is present in the same prepared room and position

### Requirement: Dungeon rendering
The system SHALL draw walls as stone terrain and floor as sand terrain for levels below 4 and dirt terrain from level 4, and SHALL show the title "Ebene <n>" for the current procedural level.

#### Scenario: Level 4
- **WHEN** level 4 is loaded
- **THEN** floor uses the dirt terrain

### Requirement: Stairs navigation
The system SHALL place an up staircase at the start and, except on the final floor, a down staircase at the end. It SHALL put the player on the up stairs, or on the down stairs when spawn-at-end is set. A staircase SHALL emit an activation only when the player body enters it and not while the player has just been placed on it, until the player has left it. Going down SHALL increment the level, clear spawn-at-end and reload the procedural world. Going up from a level above 1 SHALL decrement the level, set spawn-at-end and reload.

#### Scenario: Descend
- **WHEN** the player enters the down stairs on level 2
- **THEN** level 3 is generated/loaded and the player appears on its up stairs

#### Scenario: Arrive by stairs
- **WHEN** the player is placed on stairs
- **THEN** they do not trigger until the player leaves and re-enters

#### Scenario: Intermediate boss does not gate descent
- **WHEN** the player enters down stairs on an intermediate boss floor without defeating the boss
- **THEN** the player descends normally

#### Scenario: No descent beyond the final floor
- **WHEN** the player reaches the final floor
- **THEN** no down staircase or normal stair transition to a deeper floor is available

#### Scenario: Final boss defeated
- **WHEN** the final boss is defeated
- **THEN** the player remains on the floor and can leave through the existing stairs up

### Requirement: Leaving the dungeon
When the up stairs on level 1 are activated, the system SHALL return the player to the corresponding overworld entrance without ending the run.

#### Scenario: Exit without highscore
- **WHEN** up stairs on level 1 are used and the score is not a highscore
- **THEN** the overworld is loaded at that dungeon's entrance
- **AND** the score and run remain active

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
The goblin dungeon SHALL use only goblins for ordinary random enemy encounters and SHALL provide at least one eligible goblin for every room tier at every effective dungeon level.

#### Scenario: Random encounter is a goblin
- **WHEN** ordinary random enemy generation places an enemy in a goblin dungeon room
- **THEN** the enemy is a goblin and not a slime or skeleton

#### Scenario: Every tier has an eligible goblin
- **WHEN** an ordinary goblin dungeon room is evaluated for random enemy placement at any effective dungeon level and room tier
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

### Requirement: Goblin asset naming
Within `res://procedural/enemies/goblins`, NORMAL enemy scenes and sprite sheets SHALL use the basename `<race>_<weapon>_<armor>_<shield>`, omitting absent equipment segments. BOSS enemy scenes and sprite sheets SHALL use `<race>_boss_<level>`.

#### Scenario: Normal goblin names
- **WHEN** a NORMAL goblin has only a spear or only a sword and chain mail
- **THEN** its scene and sprite-sheet basenames are respectively `goblin_spear` or `goblin_sword_chain_mail`

#### Scenario: Boss goblin names
- **WHEN** a BOSS goblin has level 3, 5 or 7
- **THEN** its scene and sprite-sheet basenames are respectively `goblin_boss_3`, `goblin_boss_5` or `goblin_boss_7`
