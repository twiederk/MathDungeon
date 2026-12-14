# Spec Delta

## ADDED Requirements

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
The Goblin Chief SHALL be a distinct enemy, initially using the Goblin Boss appearance, combat statistics, hard overrides and loot. It SHALL NOT be included in random enemy selection. Its displayed name SHALL be German. Its spawn SHALL be a floor tile near the room center, preferring a tile that is not an entrance.

#### Scenario: Chief and ordinary boss
- **WHEN** a dungeon is generated
- **THEN** the Goblin Chief appears only in its prepared room on floor 3
- **AND** ordinary Goblin Boss random selection remains available as before

#### Scenario: Entrance-free position
- **WHEN** the prepared room has a non-entrance floor tile
- **THEN** the chief is placed on a non-entrance floor tile nearest the room center

#### Scenario: Every floor tile is an entrance
- **WHEN** every floor tile in the prepared room is an entrance
- **THEN** the chief is placed on a floor tile nearest the room center

### Requirement: Prepared encounter regeneration
The system SHALL regenerate the selected room and chief position deterministically from the same non-zero level seed, and SHALL remember the chief's defeat using the existing per-run generated-enemy persistence.

#### Scenario: Return after defeating the chief
- **WHEN** the chief is defeated and the player leaves and returns to floor 3 in the same run
- **THEN** the same room is reserved and the chief does not respawn
- **AND** other generated content retains its own cleared or picked-up state

#### Scenario: Return before defeating the chief
- **WHEN** the player leaves floor 3 without defeating the chief and returns in the same run
- **THEN** the chief is present in the same prepared room and position

## MODIFIED Requirements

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
