# Spec Delta

## MODIFIED Requirements

### Requirement: Enemy initial state
The system SHALL start an enemy at its effective max hit points, optionally mirror its sprite, and assign animated enemy sprites a randomized starting frame.

#### Scenario: Ready
- **WHEN** an enemy enters the scene
- **THEN** its hit points equal its max hit points and its sprite is flipped horizontally if the flip option is set

#### Scenario: Animated enemy starts at a randomized frame
- **WHEN** an enemy with a looping animated sprite enters the scene
- **THEN** the sprite starts at a randomly selected frame from its active animation, without requiring the frame to be unique among other enemies
- **AND** its animation continues playing normally

#### Scenario: Static enemy sprite
- **WHEN** an enemy with a static sprite enters the scene
- **THEN** its configured sprite frame remains unchanged
