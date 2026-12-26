# items-loot Specification

## Purpose
Describes collectible items (weapons, armor, healing potions, Eye of Ender, lighter), their resources and catalog, pick-up behavior, and loot dropped by defeated enemies.

## Requirements

### Requirement: Item resources
The system SHALL describe items as resources with id, name and icon. Weapons carry damage, armor carries an armor value, goods carry a level and a type (OTHER or HEALING_POTION). Their level is: weapon max(1, damage*2−2), armor armor*2, goods their level (default 1); a base item has invalid level −1. A weapon level SHALL never be 0, because 0 is reserved for goods that are available on all dungeon levels.

#### Scenario: Levels
- **WHEN** the level of a weapon with damage 3 and an armor with value 3 is requested
- **THEN** they are 4 and 6

#### Scenario: Weakest weapon level
- **WHEN** the level of a weapon with damage 1 is requested
- **THEN** it is 1, not 0

#### Scenario: Knife excluded from random room-item pools
- **WHEN** a random item pool is built for any dungeon level or room tier
- **THEN** the knife is not available for random room-item generation

### Requirement: Item catalog
The system SHALL provide an item catalog that looks up weapons, armors and goods by id and returns null for unknown ids.

#### Scenario: Unknown id
- **WHEN** a weapon id not in the catalog is requested
- **THEN** null is returned

### Requirement: Classic item set
The classic game SHALL include wooden (damage 1), stone (2) and iron (3) swords ("Holzschwert", "Steinschwert", "Eisenschwert"); leather (1), stone (2) and iron (3) helmets ("Lederhelm", "Steinhelm", "Eisenhelm"); a "Heiltrank" healing potion; an "Enderauge"; and a "Feuerzeug".

#### Scenario: Classic sword upgrade chain
- **WHEN** the classic swords are compared by damage
- **THEN** wooden is 1, stone is 2 and iron is 3

### Requirement: RPG item set
The procedural RPG mode SHALL use separate resources: weapons Messer 1, Dolch 2, Schwert 3, Eisschwert 4, Feuerschwert 5 and armors Lederruestung 1, Polsterruestung 2, Kettenruestung 3, Schuppenruestung 4, Plattenruestung 5, plus a potion with level 0.

#### Scenario: RPG starting weapon
- **WHEN** an RPG character starts
- **THEN** it holds the knife with damage 1

### Requirement: Pick-up trigger
The system SHALL emit item_picked_up when a body named "Player" enters an item's area; other bodies MUST be ignored. The game then calls the item's execute(), which applies its effect and removes the item.

#### Scenario: Non-player body
- **WHEN** a body not named "Player" enters the item
- **THEN** no signal is emitted

#### Scenario: Player touches item
- **WHEN** the player enters the item area
- **THEN** item_picked_up is emitted with the item

### Requirement: Weapons and armor pick-up
The system SHALL equip a picked-up sword or armor through the inventory (so only upgrades take effect), play the sword or helmet pickup sound, and remove the item from the world even if it was not an upgrade.

#### Scenario: Weaker sword
- **WHEN** the player picks up a sword weaker than the equipped one
- **THEN** the equipped weapon is unchanged and the item disappears

### Requirement: Healing potion pick-up
The system SHALL add a picked-up healing potion to the inventory, play the potion sound and remove the item. If the inventory rejects it, the item remains.

#### Scenario: Potion collected
- **WHEN** the player touches a healing potion
- **THEN** the potion count increases by one and the item is removed

### Requirement: Eye of Ender and lighter pick-up
The system SHALL add a picked-up Eye of Ender or lighter to the character's goods, play the victory sound (eye) or lighter sound, signal the change to the game, and remove the item.

#### Scenario: Lighter collected
- **WHEN** the player touches the lighter
- **THEN** the character has a lighter and the item is removed

### Requirement: Loot dropping
The system SHALL, when an enemy is defeated, evaluate each loot-drop definition of the enemy's stats and instantiate the item at the enemy's position under the items root for each successful roll. Definitions without an item scene are skipped. A probability of 1 always drops, 0 never drops, values outside 0..1 never drop, and others drop with that chance. Dropped items are connected to the pick-up handling.

#### Scenario: Certain drop
- **WHEN** a definition has probability 1.0
- **THEN** its item is created at the enemy position

#### Scenario: Invalid probability
- **WHEN** probability is 1.5 or −0.1
- **THEN** nothing drops

#### Scenario: Zero probability
- **WHEN** probability is 0
- **THEN** nothing drops
