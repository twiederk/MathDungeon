# Quests and Achievements Spec Delta

## MODIFIED Requirements

### Requirement: Quest log
Classic gameplay SHALL show only the seven standard quests. Inside a procedural dungeon the log SHALL show one clear quest for each of its planned floors and all of its planned boss quests, with no classic or other dungeon quests. On the procedural overworld it SHALL show no dungeon quests. Classic quests SHALL use linked achievement status and progress; boss quests SHALL complete when linked achievements unlock; each floor-clear quest SHALL use its own floor's status and progress. Progress SHALL be capped at target, with bars and counts only for targets above 1.

#### Scenario: Classic quests in classic gameplay
- **WHEN** the quest log is opened during classic gameplay
- **THEN** it shows the seven classic quests and no procedural objectives

#### Scenario: Procedural floor objective
- **WHEN** the quest log is opened inside a procedural dungeon
- **THEN** it shows a clear objective for each of that dungeon's planned floors and no classic quests
- **AND** each floor objective remains open until its floor is generated and all enemies on that floor are defeated

#### Scenario: Overworld quest log
- **WHEN** the quest log is opened on the procedural overworld
- **THEN** it opens without showing dungeon quests or reporting a missing active dungeon error

#### Scenario: All current dungeon objectives
- **WHEN** the player enters the current seven-floor dungeon with bosses on floors 3, 5, and 7
- **THEN** the quest log contains seven floor-clear quests and three boss quests

#### Scenario: Dungeon depth varies
- **WHEN** a procedural dungeon has a different number of planned floors or bosses
- **THEN** the log contains one clear quest per planned floor and one boss quest per planned boss

#### Scenario: Unvisited floor
- **WHEN** the quest log shows a floor that has not been generated
- **THEN** that floor's clear quest is open and shows no enemy count

#### Scenario: Visited floor progress persists
- **WHEN** the player defeats some but not all enemies on a generated floor and leaves it
- **THEN** that floor's quest retains its own defeated and total enemy counts
- **AND** progress on another floor does not change those counts

#### Scenario: Cleared floor remains complete
- **WHEN** the player defeats all enemies on a generated floor and leaves or revisits it
- **THEN** that floor's clear quest remains completed for the current run

#### Scenario: Generated floor without enemies
- **WHEN** a floor is generated with no enemies
- **THEN** its clear quest is completed

#### Scenario: New procedural run resets floor quests
- **WHEN** a new procedural run starts after floors were visited or cleared in a previous run
- **THEN** its floor quests reflect the new dungeon plans and no progress from the previous run

#### Scenario: Generated boss quest visibility
- **WHEN** the player enters a procedural dungeon with a plan containing BOSS-category enemies
- **THEN** a name-specific generated quest is shown for each planned boss before its floor is generated
- **AND** each quest is linked to that boss's achievement instead of a generic per-floor boss objective

#### Scenario: Generated boss quest remains after revisiting
- **WHEN** a generated boss is defeated and its floor is revisited during the current run
- **THEN** its generated quest remains listed as completed without creating a duplicate quest or reward

#### Scenario: Floor without a boss
- **WHEN** the player enters a procedural dungeon with a planned floor without a BOSS-category enemy
- **THEN** no boss quest is shown for that floor

#### Scenario: Switching dungeons
- **WHEN** the player visits one dungeon, then enters the other dungeon
- **THEN** the quest log shows only the current dungeon's objectives
- **AND** returning to the first dungeon restores its own quest progress

#### Scenario: Capped progress
- **WHEN** the player has collected 15 Eyes of Ender during classic gameplay
- **THEN** the "Aktiviere das Endportal" quest (target 12) reports progress 12 of 12

#### Scenario: Quest completion
- **WHEN** the "nether" achievement is unlocked during classic gameplay
- **THEN** the "Betritt den Nether" quest is completed

### Requirement: Generated boss quests and achievements
For each BOSS-category enemy planned for a procedural floor, the system SHALL create one quest when the procedural dungeon is created and link it to a unique achievement with a stable identity for that dungeon and boss floor. When the floor is generated, its boss SHALL use the pre-created achievement. The system SHALL award a bonus of 400 + (100 × the boss's level) when it is defeated and retain the quest and its completion state for the current run.

#### Scenario: Boss floor generated
- **WHEN** a procedural run starts with a BOSS-category enemy planned for a floor
- **THEN** one quest is created for that boss with a German title and hint based on its display name, and its linked achievement has a bonus of 400 + (100 × its level)

#### Scenario: Boss defeated
- **WHEN** a generated boss is defeated
- **THEN** its linked achievement is unlocked, its quest is completed, and its bonus is awarded exactly once in addition to the enemy's normal score

#### Scenario: Defeated boss floor revisited
- **WHEN** the player revisits a floor after defeating its boss during the current run
- **THEN** the original boss quest remains completed and no duplicate quest or reward is created

#### Scenario: Same floor in different dungeons
- **WHEN** the player defeats the floor-3 boss in one dungeon and then visits the other dungeon's floor-3 boss
- **THEN** the other boss's quest is still open and its reward remains available

#### Scenario: Floor without a boss
- **WHEN** a procedural floor is planned without a BOSS-category enemy
- **THEN** no boss quest is added for that floor
