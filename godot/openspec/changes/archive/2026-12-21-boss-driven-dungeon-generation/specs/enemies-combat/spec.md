# Spec Delta

## MODIFIED Requirements

### Requirement: Enemy statistics
The system SHALL describe each enemy by stats: name, level, category (NORMAL or BOSS), max hit points, damage, armor, arithmetic types, max number, optional time limit, loot drops and optional hurt/death sounds. The category SHALL default to NORMAL.

#### Scenario: Defaults
- **WHEN** stats do not override values
- **THEN** level is 1, category is NORMAL, max hit points 1, damage 1, armor 0, arithmetic is addition only, max number 100 and there is no time limit

#### Scenario: Existing resource
- **WHEN** an existing enemy stats resource does not specify a category
- **THEN** it is treated as NORMAL

#### Scenario: Boss resource
- **WHEN** an enemy stats resource specifies BOSS
- **THEN** that enemy is classified as a boss
