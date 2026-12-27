# Quests and Achievements Specification

## Purpose
Tracks player progress toward fixed achievements (items collected, locations conquered, bosses defeated), awards bonus points on unlock, and presents the progress as a quest log, unlock popups and recent-badge icons.

## Requirements

### Requirement: Achievement catalogue
The system SHALL retain the repeatable "dungeon" achievement for clearing a procedural floor, with its default 500-point bonus, and generated boss achievements. It SHALL NOT include classic Eyes of Ender, lighter, Ender Dragon, Nether, woodland mansion, Nether fortress or "dungeon_4" achievements.

#### Scenario: Achievement lookup
- **WHEN** the "dungeon" achievement is looked up
- **THEN** it is repeatable and has a default bonus of 500 points

#### Scenario: Classic achievements are absent
- **WHEN** the achievement catalogue is inspected
- **THEN** none of the removed classic achievement ids, including "dungeon_4", is present

### Requirement: Progress tracking
The system SHALL track score and procedural dungeon-clear progress and unlock the repeatable dungeon achievement when a registered procedural dungeon is cleared. Classic item, Ender Dragon and Nether events SHALL NOT unlock classic achievements.

#### Scenario: Eyes of Ender collected
- **WHEN** the current character collects Eyes of Ender
- **THEN** no Eyes of Ender achievement is unlocked

#### Scenario: Lighter found
- **WHEN** the current character acquires a lighter
- **THEN** no lighter achievement is unlocked

#### Scenario: Ender Dragon defeated
- **WHEN** an enemy named "Ender Dragon" is defeated
- **THEN** no Ender Dragon achievement is unlocked

#### Scenario: Nether visited
- **WHEN** the Nether is entered
- **THEN** no Nether achievement is unlocked

### Requirement: One-time and repeatable unlocking
The system SHALL unlock a non-repeatable generated boss achievement only once per game start, and SHALL allow the repeatable single-dungeon achievement to unlock again each time its condition is met.

#### Scenario: Non-repeatable achievement
- **WHEN** a generated boss already rewarded in the current run is tracked as defeated again
- **THEN** its achievement and bonus are not awarded a second time

#### Scenario: Repeatable dungeon achievement
- **WHEN** a second dungeon is cleared
- **THEN** "dungeon" is unlocked again and its bonus is awarded again

### Requirement: Location conquest
The system SHALL register enemies that belong to a named location when a level is set up, and SHALL count a dungeon location as conquered when its last registered enemy is defeated. Locations whose name begins with "dungeon" SHALL count toward the shared "dungeon" progress; classic location achievements SHALL NOT be awarded.

#### Scenario: Last enemy of a location defeated
- **WHEN** the last remaining registered enemy of a dungeon is defeated
- **THEN** the repeatable "dungeon" achievement is unlocked

#### Scenario: Enemies remain
- **WHEN** an enemy of a location is defeated while other registered enemies of that location are still alive
- **THEN** no location progress is made

#### Scenario: Four dungeons
- **WHEN** the fourth dungeon is cleared
- **THEN** the usual floor-clear reward is awarded without unlocking "dungeon_4" or awarding its additional 2,000 points

### Requirement: Dungeon clear bonus override
The system SHALL allow a bonus value to be registered for a location, and when that location is cleared the unlocked "dungeon" achievement SHALL carry the registered bonus instead of its default 500 points. If no bonus was registered, the default bonus applies.

#### Scenario: Registered bonus
- **WHEN** a dungeon with a registered bonus of 1000 is cleared
- **THEN** the emitted "dungeon" achievement has bonus 1000

### Requirement: Bonus points and score tracking
The system SHALL add an unlocked achievement's bonus to the game score when the bonus is greater than 0, and SHALL feed the current score into the "score" progress after every score change.

#### Scenario: Bonus awarded
- **WHEN** a dungeon achievement with a 500-point bonus is unlocked
- **THEN** 500 points are added to the game score

### Requirement: Achievement reset and recent unlocks
The system SHALL keep the five most recently unlocked achievement ids (oldest dropped first, repeatable ones included each time), and SHALL clear unlocked achievements, progress, recent unlocks, registered locations and generated boss quests when a new game is started from the start menu. Achievements and generated boss quests are not persisted between game starts.

#### Scenario: More than five unlocks
- **WHEN** a sixth achievement is unlocked
- **THEN** only the five most recent ids are retained

#### Scenario: New game
- **WHEN** the player starts a procedural game
- **THEN** all achievements and progress are reset

#### Scenario: New procedural run
- **WHEN** a new procedural run starts
- **THEN** generated boss quests and their achievement state from the previous run are cleared

### Requirement: Quest log
Classic gameplay SHALL create no quests. Inside a procedural dungeon the log SHALL show one clear quest for each of that dungeon's planned floors and only its planned boss quests, with no classic or other-dungeon quests. On the procedural overworld it SHALL show no dungeon quests. Boss quests SHALL complete when linked achievements unlock; each floor-clear quest SHALL use its own floor's status and progress. Progress SHALL be capped at target, with bars and counts only for targets above 1.

#### Scenario: Classic quests in classic gameplay
- **WHEN** the quest log is initialized during classic gameplay
- **THEN** no quests are created

#### Scenario: Procedural floor objective
- **WHEN** the quest log is opened inside a procedural dungeon
- **THEN** it shows a clear objective for each of that dungeon's planned floors and only that dungeon's boss quests
- **AND** it shows no classic or other-dungeon quests
- **AND** each floor objective remains open until its floor is generated and all enemies on that floor are defeated

#### Scenario: Overworld quest log
- **WHEN** the quest log is opened on the procedural overworld
- **THEN** it opens without showing dungeon quests or reporting a missing active dungeon error

#### Scenario: All current dungeon objectives
- **WHEN** the player enters the goblin dungeon with seven planned floors and bosses on floors 3, 5, and 7
- **THEN** the quest log contains seven floor-clear quests and three boss quests

#### Scenario: Dungeon depth varies
- **WHEN** a procedural dungeon has a different number of planned floors or bosses
- **THEN** the log contains one clear quest per planned floor and one boss quest per planned boss in that dungeon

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
- **WHEN** the defeated-enemy count for a generated floor exceeds its recorded total
- **THEN** the floor-clear quest reports progress capped at that total

#### Scenario: Quest completion
- **WHEN** a generated boss achievement is unlocked during procedural gameplay
- **THEN** its linked boss quest is completed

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

### Requirement: Quest log display
The system SHALL show the quest log as an overlay when the quest-log action is pressed while no other overlay is open, hide it when pressed again, and switch to it from the character sheet. Each row SHALL show a mark ("•" open, "✔" completed), the title with its bonus ("(+N Punkte)") when applicable, the hint only while open, and "x / y" progress only while open and the known target exceeds 1. Completed rows SHALL be coloured green. All quest rows SHALL remain accessible when the list exceeds the available panel space.

#### Scenario: Open quest with progress
- **WHEN** the log is shown and 2 of 4 enemies on a generated floor are defeated
- **THEN** the floor's row shows its hint and "2 / 4"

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
