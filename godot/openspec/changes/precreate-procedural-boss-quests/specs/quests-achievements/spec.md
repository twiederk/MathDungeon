# Spec Delta

## MODIFIED Requirements

### Requirement: Quest log
Classic gameplay SHALL show only the seven standard quests. Procedural gameplay SHALL show one clear quest for each planned floor and all planned boss quests from run start, with no classic quests. Classic quests SHALL use linked achievement status and progress; boss quests SHALL complete when linked achievements unlock; each floor-clear quest SHALL use its own floor's status and progress. Progress SHALL be capped at target, with bars and counts only for targets above 1.

#### Scenario: Classic quests in classic gameplay
- **WHEN** the quest log is opened during classic gameplay
- **THEN** it shows the seven classic quests and no procedural objectives

#### Scenario: Procedural floor objective
- **WHEN** the quest log is opened during procedural gameplay
- **THEN** it shows a clear objective for each planned floor and no classic quests
- **AND** each floor objective remains open until its floor is generated and all enemies on that floor are defeated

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
- **THEN** its floor quests reflect the new dungeon plan and no progress from the previous run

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

### Requirement: Quest log display
The system SHALL show the quest log as an overlay when the quest-log action is pressed while no other overlay is open, hide it when pressed again, and switch to it from the character sheet. Each row SHALL show a mark ("•" open, "✔" completed), the title with its bonus ("(+N Punkte)") when applicable, the hint only while open, and "x / y" progress only while open and the known target exceeds 1. Completed rows SHALL be coloured green. All quest rows SHALL remain accessible when the list exceeds the available panel space.

#### Scenario: Open quest with progress
- **WHEN** the log is shown and 2 of 4 dungeons are cleared
- **THEN** the dungeon row shows its hint and "2 / 4"

#### Scenario: Completed quest
- **WHEN** a quest is completed
- **THEN** its row shows "✔", no hint and no progress text

#### Scenario: Quest list exceeds the panel
- **WHEN** the quest log contains more rows than fit in the panel
- **THEN** the player can access every quest row
