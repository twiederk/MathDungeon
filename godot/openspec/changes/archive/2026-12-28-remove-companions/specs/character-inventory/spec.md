# Character Inventory Spec Delta

## MODIFIED Requirements

### Requirement: Character display
The system SHALL display the character's name, health bar (width 10 px per hit point plus 2), "Schaden: N" and "Rüstung: N" in the character widget. The character sheet (toggled by the character_sheet action, also switching from the quest log) SHALL additionally show weapon and armor rows with icon and "Name (value)" (hidden if nothing is equipped) and the goods with quantities ("xN").

#### Scenario: Toggling the sheet
- **WHEN** the character_sheet action is pressed while no overlay is shown
- **THEN** the sheet is refreshed and shown; pressing again hides it

#### Scenario: No weapon
- **WHEN** no weapon is equipped
- **THEN** the weapon row is hidden

## ADDED Requirements

### Requirement: Damage and armor calculation
The system SHALL compute damage as base damage plus equipped weapon damage, and armor as base armor plus equipped armor value. Changes to equipment or base values emit change signals.

#### Scenario: Damage with weapon
- **WHEN** a character has base damage 1 and a weapon of damage 2
- **THEN** its damage is 3

#### Scenario: Armor
- **WHEN** base armor is 1 and the equipped armor has value 3
- **THEN** armor is 4

## REMOVED Requirements

### Requirement: Damage and armor stats
**Reason**: Companion damage bonuses no longer exist.
**Migration**: Preserve base and equipment calculations and stat signals under "Damage and armor calculation".
