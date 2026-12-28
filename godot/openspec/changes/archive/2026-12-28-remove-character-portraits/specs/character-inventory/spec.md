# Character Inventory Spec Delta

## MODIFIED Requirements

### Requirement: Character display
The system SHALL display the character's name, health bar (width 10 px per hit point plus 2), "Schaden: N", "Rüstung: N", and companion counts ("Wölfe", "Allays") in the character widget. The character sheet (toggled by the character_sheet action, also switching from the quest log) SHALL additionally show weapon and armor rows with icon and "Name (value)" (hidden if nothing is equipped), the goods with quantities ("xN") and companion icons.

#### Scenario: Toggling the sheet
- **WHEN** the character_sheet action is pressed while no overlay is shown
- **THEN** the sheet is refreshed and shown; pressing again hides it

#### Scenario: No weapon
- **WHEN** no weapon is equipped
- **THEN** the weapon row is hidden

## REMOVED Requirements

### Requirement: Portraits
**Reason**: Character portraits are no longer supported.
**Migration**: Remove portrait resources and their callers; characters no longer carry a portrait.
