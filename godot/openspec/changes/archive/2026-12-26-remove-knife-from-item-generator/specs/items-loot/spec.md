# Spec Delta

## MODIFIED Requirements

### Requirement: Item resources
The system SHALL describe items as resources with id, name and icon. Weapons carry damage, armor carries an armor value, goods carry a level and a type (OTHER or HEALING_POTION). Their level is: weapon max(1, damage*2−2), armor armor*2, goods their level (default 1); a base item has invalid level −1. A weapon level SHALL never be 0, because 0 is reserved for goods that are available on all dungeon levels.

#### Scenario: Levels
- **WHEN** the level of a weapon with damage 3 and an armor with value 3 is requested
- **THEN** they are 4 and 6

#### Scenario: Weakest weapon level
- **WHEN** the level of a weapon with damage 1 is requested
- **THEN** it is 1, not 0

#### Scenario: Knife excluded from random room-item pools
- **WHEN** a random item pool is built for any dungeon level or room tier
- **THEN** the knife is not available for random room-item generation
