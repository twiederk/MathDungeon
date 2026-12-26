# Spec Delta

## MODIFIED Requirements

### Requirement: Companion pick-up
The system SHALL emit companion_picked_up when a body named "Player" enters a not-yet-following companion's pickup area. The world then records the companion's type (script class name, e.g. "Wolf") in the in-memory character's companion list and calls the companion's execute().

#### Scenario: First contact
- **WHEN** the player touches a wolf that is not following
- **THEN** "Wolf" is appended to the character's companions

#### Scenario: Already following
- **WHEN** the player touches a companion that is already following
- **THEN** no pick-up signal is emitted
