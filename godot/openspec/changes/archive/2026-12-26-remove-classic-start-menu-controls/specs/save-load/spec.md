# Spec Delta

## MODIFIED Requirements

### Requirement: Character selection and reload
The system SHALL reload the active character from its save file and restore it to full hit points when the start menu opens. A character created in the creation dialog SHALL be saved with an unused 3-digit id and become active. The start menu SHALL NOT offer character switching.

#### Scenario: Returning to the menu
- **WHEN** the start menu opens
- **THEN** the character is reloaded from disk and has full hit points

#### Scenario: Switching
- **WHEN** the start menu opens
- **THEN** there is no control to switch the active saved character
