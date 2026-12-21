# Enemies Combat Specification

## Purpose
Defines enemy statistics, enemy behaviors (stationary, patrolling, shooting, chasing) and how contact with the player starts a quiz-based fight.

## Requirements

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

### Requirement: Hard difficulty overrides
The system SHALL use the "hard" stat variants when the game difficulty is hard and the variant is set.

#### Scenario: Hard value set
- **WHEN** difficulty is hard and a hard value (hit points, damage, armor, max number, time limit) is set
- **THEN** that value is used instead of the normal one

#### Scenario: Hard value unset or normal difficulty
- **WHEN** difficulty is not hard, or the hard value is unset (or the hard arithmetic list is empty)
- **THEN** the normal value is used

### Requirement: Score value
The system SHALL award a score for defeating an enemy computed from its effective stats.

#### Scenario: Score formula
- **WHEN** an enemy is defeated
- **THEN** score = 2×max hit points + 2×damage + 2×number of arithmetic types + 4×armor, plus 4×(60 − time limit) if a time limit is set

### Requirement: Encounter triggers quiz
The system SHALL start a quiz fight when the player body enters an enemy's detection area.

#### Scenario: Player touches enemy
- **WHEN** a body named "Player" enters the detection area
- **THEN** the enemy emits an encounter and the world level opens the quiz dialog for that enemy
- **WHEN** another body enters
- **THEN** nothing happens

### Requirement: Surprise versus normal attack
The system SHALL classify an encounter as a surprise attack when the player approaches the enemy from behind.

#### Scenario: Horizontal approach
- **WHEN** the player's horizontal offset dominates and the player is on the side the enemy faces away from (right side for an unflipped sprite, left side for a flipped sprite)
- **THEN** the encounter is a surprise attack; otherwise it is normal

#### Scenario: Vertical approach
- **WHEN** the vertical offset dominates (or equals the horizontal)
- **THEN** the encounter is a surprise attack if the player is above the enemy, otherwise normal

### Requirement: Enemy damage and defeat
The system SHALL reduce an enemy's hit points by the incoming damage minus its armor, with a minimum of 1, and consider it defeated at 0 or fewer hit points.

#### Scenario: Armor reduces damage
- **WHEN** an enemy with armor 2 is hurt for 5
- **THEN** it loses 3 hit points

#### Scenario: Minimum damage
- **WHEN** damage is not greater than armor
- **THEN** the enemy still loses 1 hit point

#### Scenario: Feedback and defeat
- **WHEN** an enemy in the scene is hurt
- **THEN** a hurt sound (or death sound if defeated; stats-specific or default) plays and a hit effect animation spawns at its position and removes itself when finished
- **AND** when defeated the enemy emits a defeated signal, which the world level uses to drop loot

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

### Requirement: Patrolling enemies
The system SHALL move patrolling enemies along a path at constant speed starting from a random position.

#### Scenario: Patrol
- **WHEN** a patrolling enemy spawns
- **THEN** it starts at a random point of its path and advances by its patrol speed (default 50) each second, forwarding its encounters

#### Scenario: Defeated patroller
- **WHEN** the contained enemy is defeated and removed
- **THEN** the patrol path node removes itself

### Requirement: Shooting enemies
The system SHALL make shooting enemies fire projectiles at the player while the player is within the shooting area.

#### Scenario: Player enters range
- **WHEN** the player enters the shooting area
- **THEN** the enemy fires immediately at the player's direction and then fires again each time its timer elapses, cycling through its list of fire delays (default 2 seconds)

#### Scenario: Player leaves range
- **WHEN** the player exits the shooting area
- **THEN** shooting stops and the delay sequence resets

### Requirement: Projectiles
The system SHALL make projectiles fly straight at a fixed speed and start a normal-attack quiz when they hit the player.

#### Scenario: Hit player
- **WHEN** a projectile (default speed 300, no gravity) hits the "Player" body
- **THEN** an encounter with a fresh enemy built from the projectile's stats is emitted as a normal attack and the projectile disappears

#### Scenario: Hit wall or leave screen
- **WHEN** a projectile hits the tile map or leaves the screen
- **THEN** it disappears

### Requirement: Chasing iron golem
The system SHALL keep iron golems friendly until a nearby villager is defeated, after which they chase the player.

#### Scenario: Aggro
- **WHEN** a villager is defeated within the golem's aggro radius (default 220)
- **THEN** a friendly golem becomes hostile, targets the player and plays a hostile sound

#### Scenario: Chase and calm down
- **WHEN** a hostile golem is within the calm-down distance (default 500)
- **THEN** it moves toward the player at its chase speed (default 180), facing its movement direction
- **WHEN** the player is farther away than that distance
- **THEN** the golem becomes friendly again and stops

#### Scenario: Golem defeated
- **WHEN** the golem's enemy is defeated
- **THEN** the golem forwards the defeat and removes itself
