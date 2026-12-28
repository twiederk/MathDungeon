# Classic World Spec Delta

## MODIFIED Requirements

### Requirement: World level setup
The system SHALL, on load of a world level, apply the start position, connect enemy and item signals, restrict camera and map borders to the used rectangle of the tile map, show the player stats sheet with hit points, damage and armor, and display the level title.

#### Scenario: Map limits
- **WHEN** a level loads
- **THEN** north/south/west/east limits equal the used tile-map rectangle edges in pixels and are applied to the borders and the player camera

#### Scenario: Stats update
- **WHEN** the character's hit points, damage or armor change
- **THEN** the stats sheet is refreshed

### Requirement: Simulation pauses with UI
The system SHALL disable processing of the player and enemies whenever the session display state is not NONE (quiz dialog, pause menu, quest log, character sheet), and re-enable it when the state returns to NONE.

#### Scenario: Quiz opens
- **WHEN** the display state changes to QUIZ_DIALOG
- **THEN** player and enemies stop processing

## ADDED Requirements

### Requirement: Enemy and item interaction
The system SHALL open the quiz dialog when an enemy emits an encounter, drop loot at the defeated enemy's position, and execute picked-up items. Defeating a villager SHALL notify all enemies that implement the villager-defeated handler (iron golems).

#### Scenario: Villager defeated
- **WHEN** an enemy in group "villagers" is defeated
- **THEN** enemies with an on_villager_defeated method are told the villager's position and the player

## REMOVED Requirements

### Requirement: Enemy, item and companion interaction
**Reason**: Companion interaction is removed and the remaining behavior has a companion-free requirement.
**Migration**: Preserve enemy encounters, loot, item pickup and villager-defeat handling under "Enemy and item interaction".
