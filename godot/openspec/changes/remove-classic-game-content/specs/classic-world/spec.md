# Spec Delta

## MODIFIED Requirements

### Requirement: World level setup
The system SHALL, on load of a world level, apply the start position, connect enemy/item/companion signals, restrict camera and map borders to the used rectangle of the tile map, show the player stats sheet with hit points, damage and armor, set up companions, show the countdown timer widget only in timed-run mode, and display the level title.

#### Scenario: Map limits
- **WHEN** a level loads
- **THEN** north/south/west/east limits equal the used tile-map rectangle edges in pixels and are applied to the borders and the player camera

#### Scenario: Stats update
- **WHEN** the character's hit points, damage or armor change
- **THEN** the stats sheet is refreshed

## REMOVED Requirements

### Requirement: Spawn position depends on the entered location
**Reason**: The hand-authored classic locations that use portal-based spawn points are being retired.
**Migration**: Procedural worlds continue to use their generated start position; no classic portal return behavior is required.

### Requirement: Cave entrance transition
**Reason**: Classic cave entrance scenes are being removed.
**Migration**: Remove classic cave-transition references; procedural dungeon progression remains unchanged.

### Requirement: Nether portal needs a lighter
**Reason**: Classic nether portal scenes are being removed.
**Migration**: Remove classic nether-transition references; procedural dungeon progression remains unchanged.

### Requirement: End portal needs twelve eyes of ender
**Reason**: Classic end portal scenes are being removed.
**Migration**: Remove classic end-portal references; procedural dungeon progression remains unchanged.
