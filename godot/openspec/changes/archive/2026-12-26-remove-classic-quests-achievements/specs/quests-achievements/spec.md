# Spec Delta

## MODIFIED Requirements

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
Procedural gameplay SHALL show one clear quest for each planned floor and all planned boss quests from run start, with no classic quests. Boss quests SHALL complete when linked achievements unlock; each floor-clear quest SHALL use its own floor's status and progress. Progress SHALL be capped at target, with bars and counts only for targets above 1.

#### Scenario: Classic quests in classic gameplay
- **WHEN** the quest log is initialized in the remaining classic run state
- **THEN** no classic quests are created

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
- **WHEN** all enemies on a generated floor are defeated
- **THEN** the floor-clear quest reports no more defeated enemies than its recorded total

#### Scenario: Quest completion
- **WHEN** a generated boss achievement is unlocked during procedural gameplay
- **THEN** its linked boss quest is completed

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
