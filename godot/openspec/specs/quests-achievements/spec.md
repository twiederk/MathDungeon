# Quests and Achievements Specification

## Purpose
Tracks player progress toward fixed achievements (items collected, locations conquered, bosses defeated), awards bonus points on unlock, and presents the progress as a quest log, unlock popups and recent-badge icons.

## Requirements

### Requirement: Achievement catalogue
The system SHALL define a baseline set of achievements, each with a title, description, target count, progress type, badge graphic and bonus points: "eyes_4" (4 Enderaugen, 250), "eyes_8" (8, 500), "eyes_12" (12, 1000), "lighter" (250), "enderdragon" (1000), "nether" (1000), "woodland_mansion" (1000), "nether_fortress" (1500), "dungeon" (1 dungeon, 500, repeatable) and "dungeon_4" (4 dungeons, 2000).

#### Scenario: Achievement lookup
- **WHEN** the achievement "eyes_12" is looked up
- **THEN** it has target 12, progress type "eyes_of_ender" and bonus 1000

### Requirement: Progress tracking
The system SHALL maintain a progress counter per type (score, eyes_of_ender, lighter, enderdragon, nether, dungeon) and SHALL unlock every achievement of that type whose target is reached whenever the counter changes.

#### Scenario: Eyes of Ender collected
- **WHEN** the current character's number of Eyes of Ender changes to 4
- **THEN** the progress "eyes_of_ender" is set to 4 and "eyes_4" is unlocked

#### Scenario: Lighter found
- **WHEN** the current character acquires the lighter
- **THEN** the progress "lighter" becomes 1 and the "lighter" achievement is unlocked

#### Scenario: Ender Dragon defeated
- **WHEN** an enemy named "Ender Dragon" is defeated
- **THEN** the progress "enderdragon" is increased by 1 and the "enderdragon" achievement is unlocked

#### Scenario: Nether visited
- **WHEN** the Nether is entered
- **THEN** the progress "nether" is increased by 1 and the "nether" achievement is unlocked on the first visit

### Requirement: One-time and repeatable unlocking
The system SHALL unlock a non-repeatable achievement only once per game start, and SHALL allow repeatable achievements (the single-dungeon achievement) to unlock again each time their condition is met.

#### Scenario: Non-repeatable achievement
- **WHEN** the progress changes again after "nether" was already unlocked
- **THEN** "nether" is not unlocked a second time

#### Scenario: Repeatable dungeon achievement
- **WHEN** a second dungeon is cleared
- **THEN** "dungeon" is unlocked again and its bonus is awarded again

### Requirement: Location conquest
The system SHALL register all enemies that belong to a named location when a level is set up, and SHALL count the location as conquered when the last registered enemy of that location is defeated. All locations whose name begins with "dungeon" SHALL count toward the shared "dungeon" progress.

#### Scenario: Last enemy of a location defeated
- **WHEN** the last remaining registered enemy of "woodland_mansion" is defeated
- **THEN** the "woodland_mansion" achievement is unlocked

#### Scenario: Enemies remain
- **WHEN** an enemy of a location is defeated while other registered enemies of that location are still alive
- **THEN** no location progress is made

#### Scenario: Four dungeons
- **WHEN** the fourth dungeon is cleared
- **THEN** "dungeon_4" is unlocked

### Requirement: Dungeon clear bonus override
The system SHALL allow a bonus value to be registered for a location, and when that location is cleared the unlocked "dungeon" achievement SHALL carry the registered bonus instead of its default 500 points. If no bonus was registered, the default bonus applies.

#### Scenario: Registered bonus
- **WHEN** a dungeon with a registered bonus of 1000 is cleared
- **THEN** the emitted "dungeon" achievement has bonus 1000

### Requirement: Bonus points and score tracking
The system SHALL add an unlocked achievement's bonus to the game score when the bonus is greater than 0, and SHALL feed the current score into the "score" progress after every score change.

#### Scenario: Bonus awarded
- **WHEN** the "lighter" achievement is unlocked
- **THEN** 250 points are added to the game score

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

### Requirement: Unlock popup and badges
The system SHALL, for each unlocked achievement, play the achievement sound and queue a popup showing the title, description and "+N Punkte!" (if the bonus is above 0), displaying queued popups one after another, each for 5 seconds. The system SHALL show up to five badge icons of the most recent unlocks, newest first, falling back to the dungeon badge if an achievement has no graphic, with empty slots dimmed, and SHALL animate the newest badge on each unlock.

#### Scenario: Two quick unlocks
- **WHEN** two achievements unlock while a popup is showing
- **THEN** the second popup is shown after the first has slid out

#### Scenario: Empty badge slots
- **WHEN** fewer than five achievements have been unlocked
- **THEN** remaining badge slots show no icon and are dimmed
