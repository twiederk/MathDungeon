# Spec Delta

## ADDED Requirements

### Requirement: Procedural standard character name
The system SHALL assign the procedural game's standard character the display name "Spieler".

#### Scenario: Procedural run starts
- **WHEN** a procedural run creates its standard character
- **THEN** the character's name is "Spieler"

## MODIFIED Requirements

### Requirement: Health meter and stats sheet
The system SHALL draw the health meter as a full bar of width hit points × 10 + 2 pixels over an empty bar of width max hit points × 10 + 2 pixels. The in-game stats sheet SHALL show the active character's name above the health meter, "Schaden: N" and "Rüstung: N", and update when the character's stats change.

#### Scenario: Character name in gameplay stats
- **WHEN** a classic or procedural game world is active
- **THEN** the active character's name is shown above the health meter in the in-game stats sheet

#### Scenario: Damage taken
- **WHEN** hit points are 3 of 5
- **THEN** the full bar is 32 pixels wide and the empty bar 52 pixels wide
