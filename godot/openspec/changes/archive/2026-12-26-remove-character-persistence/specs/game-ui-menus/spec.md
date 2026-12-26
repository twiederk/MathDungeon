# Spec Delta

## MODIFIED Requirements

### Requirement: Character creation dialog
The system SHALL let the player enter a name (trimmed, truncated to 16 characters) and choose a portrait from the catalogue (the default "000" is highlighted initially). Creating with an empty name SHALL show "Bitte einen Namen eingeben." (cleared on further typing) and not create a character. A successful creation SHALL equip a wooden sword, make the in-memory character active and return to the start menu; cancel returns without creating.

#### Scenario: Empty name
- **WHEN** the player presses create with a blank name
- **THEN** the error message is shown and the dialog stays open

#### Scenario: Portrait selection
- **WHEN** the player selects another portrait
- **THEN** only that portrait is highlighted

#### Scenario: Successful creation
- **WHEN** the player creates a character with a valid name
- **THEN** that character becomes active without writing a save file
