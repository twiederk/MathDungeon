# Spec Delta

## ADDED Requirements

### Requirement: Boss-driven dungeon depth
The highest level among cataloged BOSS goblins SHALL determine the final dungeon floor. The current boss levels SHALL be 3, 5 and 7, making floor 7 the final floor.

#### Scenario: Catalog determines depth
- **WHEN** the highest cataloged boss level changes
- **THEN** the final dungeon floor changes to that level without a hardcoded floor limit

#### Scenario: No boss in catalog
- **WHEN** generation cannot determine a final floor because the catalog contains no boss
- **THEN** generation reports an error instead of silently choosing a final floor

### Requirement: Goblin boss roster
The catalog SHALL include the Goblin-König as a level-3 BOSS, two additional goblin BOSS enemies at levels 5 and 7, and a level-7 NORMAL goblin. Each new goblin SHALL use its own supplied sprite sheet, distinct from existing goblin sprite sheets. All other existing enemies SHALL remain NORMAL.

#### Scenario: Boss floors
- **WHEN** floors 3, 5 and 7 are generated
- **THEN** each contains its corresponding boss

#### Scenario: Ordinary level-7 goblin
- **WHEN** a level-7 ordinary enemy pool is built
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

## MODIFIED Requirements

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
- **THEN** no ordinary enemy is placed in that room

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
- **WHEN** a dungeon is generated
- **THEN** the Goblin-König appears only in its prepared room on floor 3
- **AND** ordinary Goblin Gladiator random selection remains available

#### Scenario: Room center is an entrance
- **WHEN** the prepared room center is an entrance
- **THEN** the boss is placed at the room center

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
