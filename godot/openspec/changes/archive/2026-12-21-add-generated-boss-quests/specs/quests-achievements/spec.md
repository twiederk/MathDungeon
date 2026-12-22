# Spec Delta

## MODIFIED Requirements

### Requirement: Achievement catalogue
The system SHALL define a baseline set of achievements, each with a title, description, target count, progress type, badge graphic and bonus points: "eyes_4" (4 Enderaugen, 250), "eyes_8" (8, 500), "eyes_12" (12, 1000), "lighter" (250), "enderdragon" (1000), "nether" (1000), "woodland_mansion" (1000), "nether_fortress" (1500), "dungeon" (1 dungeon, 500, repeatable) and "dungeon_4" (4 dungeons, 2000).

#### Scenario: Achievement lookup
- **WHEN** the achievement "eyes_12" is looked up
- **THEN** it has target 12, progress type "eyes_of_ender" and bonus 1000

### Requirement: Achievement reset and recent unlocks
The system SHALL keep the five most recently unlocked achievement ids (oldest dropped first, repeatable ones included each time), and SHALL clear unlocked achievements, progress, recent unlocks, registered locations and generated boss quests when a new game is started from the start menu. Achievements and generated boss quests are not persisted between game starts.

#### Scenario: More than five unlocks
- **WHEN** a sixth achievement is unlocked
- **THEN** only the five most recent ids are retained

#### Scenario: New game
- **WHEN** the player starts a classic or generic game
- **THEN** all achievements and progress are reset

#### Scenario: New procedural run
- **WHEN** a new procedural run starts
- **THEN** generated boss quests and their achievement state from the previous run are cleared

### Requirement: Quest log
The system SHALL provide a quest log containing the seven standard quests (4 Dungeons, Waldanwesen, Nether-Portal aktivieren, Nether betreten, Nether-Festung, Endportal aktivieren, Enderdrachen besiegen) and the generated boss quests defined below. Generated boss quests SHALL accumulate for the current run. A quest SHALL be completed exactly when its linked achievement is unlocked; otherwise it is open. Progress SHALL be the current progress of the achievement's type capped at its target, and a progress bar/count SHALL only apply to achievements with a target above 1.

#### Scenario: Quest completion
- **WHEN** the "nether" achievement is unlocked
- **THEN** the "Betritt den Nether" quest is completed

#### Scenario: Capped progress
- **WHEN** the player has collected 15 Eyes of Ender
- **THEN** the "Aktiviere das Endportal" quest (target 12) reports progress 12 of 12

## ADDED Requirements

### Requirement: Generated boss quests and achievements
For each BOSS-category enemy in a generated procedural floor, the system SHALL create one quest linked to a unique achievement for that boss, award a bonus of 400 + (100 × the boss's level) when it is defeated, and retain the quest and its completion state for the current run.

#### Scenario: Boss floor generated
- **WHEN** a procedural floor is generated with a BOSS-category enemy
- **THEN** one quest is added for that boss with a German title and hint based on its display name, and its linked achievement has a bonus of 400 + (100 × its level)

#### Scenario: Boss defeated
- **WHEN** a generated boss is defeated
- **THEN** its linked achievement is unlocked, its quest is completed, and its bonus is awarded exactly once in addition to the enemy's normal score

#### Scenario: Defeated boss floor revisited
- **WHEN** the player revisits a floor after defeating its boss during the current run
- **THEN** the original boss quest remains completed and no duplicate quest or reward is created

#### Scenario: Floor without a boss
- **WHEN** a procedural floor is generated without a BOSS-category enemy
- **THEN** no boss quest is added for that floor
