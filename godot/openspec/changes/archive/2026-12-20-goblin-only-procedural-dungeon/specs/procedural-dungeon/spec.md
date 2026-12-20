# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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
