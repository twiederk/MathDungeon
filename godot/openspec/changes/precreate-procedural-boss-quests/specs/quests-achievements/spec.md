# Spec Delta

## MODIFIED Requirements

### Requirement: Quest log
Classic gameplay SHALL show only the seven standard quests. During procedural gameplay, the system SHALL show the current-floor-clear objective and all planned boss quests from run start, with no classic quests. Classic quests SHALL use linked achievement status and progress; boss quests SHALL complete when linked achievements unlock; the floor-clear objective SHALL use current-floor status and progress. Progress SHALL be capped at target, with bars and counts only for targets above 1.

#### Scenario: Classic quests in classic gameplay
- **WHEN** the quest log is opened during classic gameplay
- **THEN** it shows the seven classic quests and no procedural objectives

#### Scenario: Procedural floor objective
- **WHEN** the quest log is opened during procedural gameplay
- **THEN** it shows the current floor's clear objective and no classic quests
- **AND** the floor objective remains open until all enemies on that floor are defeated

#### Scenario: Generated boss quest visibility
- **WHEN** a procedural run starts with a plan containing BOSS-category enemies
- **THEN** a name-specific generated quest is shown for each planned boss before its floor is generated
- **AND** each quest is linked to that boss's achievement instead of a generic per-floor boss objective

#### Scenario: Generated boss quest remains after revisiting
- **WHEN** a generated boss is defeated and its floor is revisited during the current run
- **THEN** its generated quest remains listed as completed without creating a duplicate quest or reward

#### Scenario: Floor without a boss
- **WHEN** a procedural run starts with a planned floor without a BOSS-category enemy
- **THEN** no boss quest is shown for that floor

#### Scenario: Capped progress
- **WHEN** the player has collected 15 Eyes of Ender during classic gameplay
- **THEN** the "Aktiviere das Endportal" quest (target 12) reports progress 12 of 12

#### Scenario: Quest completion
- **WHEN** the "nether" achievement is unlocked during classic gameplay
- **THEN** the "Betritt den Nether" quest is completed

### Requirement: Generated boss quests and achievements
For each BOSS-category enemy planned for a procedural floor, the system SHALL create one quest when the procedural dungeon is created and link it to a unique achievement with a stable identity for that boss floor. When the floor is generated, its boss SHALL use the pre-created achievement. The system SHALL award a bonus of 400 + (100 × the boss's level) when it is defeated and retain the quest and its completion state for the current run.

#### Scenario: Boss floor generated
- **WHEN** a procedural run starts with a BOSS-category enemy planned for a floor
- **THEN** one quest is created for that boss with a German title and hint based on its display name, and its linked achievement has a bonus of 400 + (100 × its level)

#### Scenario: Boss defeated
- **WHEN** a generated boss is defeated
- **THEN** its linked achievement is unlocked, its quest is completed, and its bonus is awarded exactly once in addition to the enemy's normal score

#### Scenario: Defeated boss floor revisited
- **WHEN** the player revisits a floor after defeating its boss during the current run
- **THEN** the original boss quest remains completed and no duplicate quest or reward is created

#### Scenario: Floor without a boss
- **WHEN** a procedural floor is planned without a BOSS-category enemy
- **THEN** no boss quest is added for that floor
