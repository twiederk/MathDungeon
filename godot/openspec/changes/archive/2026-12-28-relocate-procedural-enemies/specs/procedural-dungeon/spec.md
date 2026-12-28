## MODIFIED Requirements

### Requirement: Goblin Chief identity and placement
The Goblin-König SHALL use the `res://enemies/goblins/goblin_boss_3.png` sprite sheet, retain the Chief's combat statistics and hard overrides, and drop one guaranteed Schwert instead of an Eisschwert. Bosses SHALL NOT be included in random enemy selection. Bosses SHALL have German display names and spawn at their room centers.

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
- **THEN** its animation uses its own supplied sprite sheet from `res://enemies/goblins`

### Requirement: Goblin asset naming
Within `res://enemies/goblins`, NORMAL enemy scenes and sprite sheets SHALL use the basename `<race>_<weapon>_<armor>_<shield>`, omitting absent equipment segments. BOSS enemy scenes and sprite sheets SHALL use `<race>_boss_<level>`.

#### Scenario: Normal goblin names
- **WHEN** a NORMAL goblin has only a spear or only a sword and chain mail
- **THEN** its scene and sprite-sheet basenames are respectively `goblin_spear` or `goblin_sword_chain_mail`

#### Scenario: Boss goblin names
- **WHEN** a BOSS goblin has level 3, 5 or 7
- **THEN** its scene and sprite-sheet basenames are respectively `goblin_boss_3`, `goblin_boss_5` or `goblin_boss_7`
