# character-inventory Specification

## Purpose
Describes the player character: creation, portraits, stats (health, damage, armor), the inventory with equipped weapon, armor and goods, display of these values, and player movement.

## Requirements

### Requirement: Character creation
The system SHALL let the player create a character by entering a name and choosing a portrait from the portrait catalog. The name is trimmed and truncated to 16 characters. An empty name MUST be rejected with the message "Bitte einen Namen eingeben." and no character is created. A new character starts with the wooden sword equipped, is saved, becomes the current character and the start menu is shown.

#### Scenario: Valid name
- **WHEN** the player enters "  Anna  " and presses create
- **THEN** a character named "Anna" with the selected portrait and the wooden sword is saved and made current

#### Scenario: Empty name
- **WHEN** the player presses create with an empty or whitespace-only name
- **THEN** the error "Bitte einen Namen eingeben." is shown and nothing is saved

#### Scenario: Long name
- **WHEN** the name is longer than 16 characters
- **THEN** only the first 16 characters (after trimming) are used

### Requirement: Character identifiers
The system SHALL assign each new character a zero-padded 3-digit id, starting the search at the number of existing characters and skipping ids that already exist. The default portrait "000" is preselected and highlighted in the dialog.

#### Scenario: Id collision
- **WHEN** the id derived from the character count is already taken
- **THEN** the next free id is used

### Requirement: Default and RPG characters
The system SHALL ensure on startup that a default character (id "000", name "Steve", portrait "000") exists and load it as the current character. For the procedural RPG mode it SHALL be able to start a fresh character (id "rpg_default", name "Steve") equipped with the RPG knife and make it current.

#### Scenario: First start
- **WHEN** the character manager is ready and no character "000" exists
- **THEN** "Steve" is created and saved, then loaded as the current character

#### Scenario: RPG start
- **WHEN** an RPG character is started
- **THEN** the current character is a new "Steve" with the knife equipped

### Requirement: Portraits
The system SHALL resolve a character's portrait through the portrait catalog by id, providing a texture and an idle texture. Looking up an unknown id MUST yield no portrait (and no texture). The classic player sprite uses the portrait's idle texture.

#### Scenario: Unknown portrait
- **WHEN** the catalog is asked for an id it does not contain
- **THEN** it returns null

### Requirement: Hit points and healing
The system SHALL keep hit points within 0 and the maximum (default 5). Taking a hit SHALL reduce hit points by the damage minus the character's armor, but at least 1. A healing potion SHALL only be used if hit points are below maximum and a potion is in the inventory; using it consumes one potion and restores full health. The character state is saved on every change of hit points above 0.

#### Scenario: Armor reduces damage
- **WHEN** a character with armor 2 is hurt for 3
- **THEN** 1 hit point is lost

#### Scenario: Minimum damage
- **WHEN** armor is greater than or equal to the damage
- **THEN** exactly 1 hit point is lost

#### Scenario: Potion at full health
- **WHEN** the player presses the potion key at full health
- **THEN** no potion is consumed and false is returned

#### Scenario: Potion used
- **WHEN** the character is wounded and has a healing potion
- **THEN** one potion is removed and hit points become the maximum

### Requirement: Damage and armor stats
The system SHALL compute damage as base damage plus equipped weapon damage plus 1 per Wolf companion, and armor as base armor plus equipped armor value. Changes to equipment or base values emit change signals and are saved.

#### Scenario: Damage with companions
- **WHEN** a character has base damage 0, a weapon of damage 2 and two wolves
- **THEN** its damage is 4

#### Scenario: Armor
- **WHEN** base armor is 1 and the equipped armor has value 3
- **THEN** armor is 4

### Requirement: Equipping weapons and armor
The system SHALL equip a weapon or armor only if it is better (strictly greater damage or armor value) than the currently equipped one, and report whether it was equipped. A null resource MUST be rejected. Weaker or equal items leave the equipment unchanged.

#### Scenario: Upgrade
- **WHEN** an iron sword (damage 3) is picked up while the wooden sword (damage 1) is equipped
- **THEN** the iron sword becomes equipped

#### Scenario: Downgrade
- **WHEN** a weaker or equal weapon is offered
- **THEN** the equipped weapon stays and equipping returns false

### Requirement: Goods inventory
The system SHALL store goods in a list. Healing potions can be added only if the resource is of healing-potion type and are counted and consumed one at a time. Other goods (Enderauge, Feuerzeug) are added through equip_good; the character counts Eyes of Ender by id "eye_of_ender" and has a lighter if a good with id "lighter" exists. Inventory changes SHALL still be notified without dedicated Eye of Ender or lighter signals.

#### Scenario: Add non-potion as potion
- **WHEN** a non-potion good is passed to add_potion
- **THEN** it is rejected

#### Scenario: Eye of Ender count
- **WHEN** two Eyes of Ender are equipped
- **THEN** the eye count is 2 and inventory change is notified

### Requirement: Persistence of character state
The system SHALL save the character whenever health, base damage, base armor, inventory or companions change, and restore name, portrait, hit points (clamped to the maximum), base values, weapon, armor and companions when loading.

#### Scenario: Loading
- **WHEN** a character is loaded with hit points above maximum
- **THEN** hit points are clamped to the maximum

### Requirement: Character display
The system SHALL display the character's name, health bar (width 10 px per hit point plus 2), "Schaden: N", "Rüstung: N", companion counts ("Wölfe", "Allays") and portrait in the character widget. The character sheet (toggled by the character_sheet action, also switching from the quest log) SHALL additionally show weapon and armor rows with icon and "Name (value)" (hidden if nothing is equipped), the goods with quantities ("xN") and companion icons.

#### Scenario: Toggling the sheet
- **WHEN** the character_sheet action is pressed while no overlay is shown
- **THEN** the sheet is refreshed and shown; pressing again hides it

#### Scenario: No weapon
- **WHEN** no weapon is equipped
- **THEN** the weapon row is hidden

### Requirement: Player movement
The system SHALL move the player with the move_left/right/up/down input vector at speed 200, multiplied by 1.4 while sprint is held. The use_potion action uses a healing potion. Movement animation switches between moving and idle; the classic player flips its sprite horizontally when moving right, the RPG player when moving left and blends the animation by direction. The camera limits can be set per level.

#### Scenario: Sprinting
- **WHEN** sprint is held while moving
- **THEN** speed is 280

#### Scenario: Standing still
- **WHEN** no direction is pressed
- **THEN** the idle animation condition is set
