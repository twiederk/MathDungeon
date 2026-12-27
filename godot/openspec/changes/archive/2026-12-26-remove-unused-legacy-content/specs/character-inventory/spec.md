# Spec Delta

## MODIFIED Requirements

### Requirement: Portraits
The system SHALL resolve a character's portrait through the portrait catalog by id, providing a texture and an idle texture. Looking up an unknown id MUST yield no portrait (and no texture).

#### Scenario: Unknown portrait
- **WHEN** the catalog is asked for an id it does not contain
- **THEN** it returns null

### Requirement: Player movement
The system SHALL move the player with the move_left/right/up/down input vector at speed 200, multiplied by 1.4 while sprint is held. The use_potion action uses a healing potion. Movement animation switches between moving and idle; the RPG player flips its sprite horizontally when moving left and blends the animation by direction. The camera limits can be set per level.

#### Scenario: Sprinting
- **WHEN** sprint is held while moving
- **THEN** speed is 280

#### Scenario: Standing still
- **WHEN** no direction is pressed
- **THEN** the idle animation condition is set

## REMOVED Requirements

### Requirement: Character creation
**Reason**: The character-creation flow is not available in the shipped procedural-only game.
**Migration**: Start a procedural run to use the standard "Spieler" character; no saved character data migration is required.
