# Spec Delta

## MODIFIED Requirements

### Requirement: Character creation
The system SHALL let the player create an in-memory character by entering a name and choosing a portrait from the portrait catalog. The name is trimmed and truncated to 16 characters. An empty name MUST be rejected with the message "Bitte einen Namen eingeben." and no character is created. A new character starts with the wooden sword equipped, becomes the current character and the start menu is shown.

#### Scenario: Valid name
- **WHEN** the player enters "  Anna  " and presses create
- **THEN** a character named "Anna" with the selected portrait and the wooden sword is made current

#### Scenario: Empty name
- **WHEN** the player presses create with an empty or whitespace-only name
- **THEN** the error "Bitte einen Namen eingeben." is shown and no character is created

#### Scenario: Long name
- **WHEN** the name is longer than 16 characters
- **THEN** only the first 16 characters (after trimming) are used

### Requirement: Default and RPG characters
The system SHALL initialize a usable default character in memory at startup. For procedural play it SHALL create a fresh character named "Spieler", equipped with the RPG knife, and make it current.

#### Scenario: First start
- **WHEN** the character manager is ready
- **THEN** a default character is available without reading or creating a save

#### Scenario: RPG start
- **WHEN** an RPG character is started
- **THEN** the current character is a new "Spieler" with the knife equipped

### Requirement: Hit points and healing
The system SHALL keep hit points within 0 and the maximum (default 5). Taking a hit SHALL reduce hit points by the damage minus the character's armor, but at least 1. A healing potion SHALL only be used if hit points are below maximum and a potion is in the inventory; using it consumes one potion and restores full health.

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
The system SHALL compute damage as base damage plus equipped weapon damage plus 1 per Wolf companion, and armor as base armor plus equipped armor value. Changes to equipment or base values emit change signals.

#### Scenario: Damage with companions
- **WHEN** a character has base damage 0, a weapon of damage 2 and two wolves
- **THEN** its damage is 4

#### Scenario: Armor
- **WHEN** base armor is 1 and the equipped armor has value 3
- **THEN** armor is 4

## REMOVED Requirements

### Requirement: Character identifiers
**Reason**: Persisted characters and unique save-file ids are no longer used.
**Migration**: The default portrait remains preselected in the legacy dialog.

### Requirement: Persistence of character state
**Reason**: Character state is no longer saved or loaded.
**Migration**: Changes remain in memory until a fresh character is started.
