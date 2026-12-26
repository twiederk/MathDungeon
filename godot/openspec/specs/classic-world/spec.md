# classic-world Specification

## Purpose
Describes the hand-built classic world levels (overworld, nether), their shared setup, the location triggers connecting them (cave entrance, nether portal, end portal), and the session flow for timed runs, game over, and victory.

## Requirements

### Requirement: World level setup
The system SHALL, on load of a world level, apply the start position, connect enemy/item/companion signals, restrict camera and map borders to the used rectangle of the tile map, show the player stats sheet with hit points, damage and armor, set up companions, show the countdown timer widget only in timed-run mode, and display the level title.

#### Scenario: Map limits
- **WHEN** a level loads
- **THEN** north/south/west/east limits equal the used tile-map rectangle edges in pixels and are applied to the borders and the player camera

#### Scenario: Stats update
- **WHEN** the character's hit points, damage or armor change
- **THEN** the stats sheet is refreshed

### Requirement: Simulation pauses with UI
The system SHALL disable processing of the player, enemies and companions whenever the session display state is not NONE (quiz dialog, pause menu, quest log, character sheet), and re-enable it when the state returns to NONE.

#### Scenario: Quiz opens
- **WHEN** the display state changes to QUIZ_DIALOG
- **THEN** player, enemies and companions stop processing

### Requirement: Enemy, item and companion interaction
The system SHALL open the quiz dialog when an enemy emits an encounter, drop loot at the defeated enemy's position, execute picked-up items, and register a picked-up companion with the character and make it follow the player. Defeating a villager SHALL notify all enemies that implement the villager-defeated handler (iron golems).

#### Scenario: Villager defeated
- **WHEN** an enemy in group "villagers" is defeated
- **THEN** enemies with an on_villager_defeated method are told the villager's position and the player

### Requirement: Level title banner
The system SHALL show a dungeon title banner once when the player first enters its trigger area, fade it out, then remove it, and SHALL not trigger again.

#### Scenario: First entry
- **WHEN** the body named "Player" enters the trigger area for the first time
- **THEN** the title label becomes visible, the "fade_out" animation plays, monitoring stops, and the node is freed after the animation

### Requirement: Timed run
The system SHALL, in TIMED_RUN game mode, count down from 600 seconds (default) only while a run is active and the simulation is running, emit time updates, and on reaching zero end the run, reset the display state to NONE, and switch to the name-entry dialog if the score is a highscore, otherwise to the highscore screen. In NORMAL mode no timer runs.

#### Scenario: Timer paused
- **WHEN** a quiz dialog is open during a timed run
- **THEN** the remaining time does not decrease

#### Scenario: Time expires
- **WHEN** remaining time reaches 0 with a non-highscore score
- **THEN** the highscore GUI scene is loaded

### Requirement: Game over and victory
The system SHALL end the game when the player's hit points reach 0 after a wrong answer or time-limit timeout in a quiz, showing "Du hast alle Lebenspunkte verloren." with a name-entry button if the score is a highscore ("Du hast einen neuen Bestenwert erspielt!!!") or a main-menu button otherwise ("Du hast verloren."). The system SHALL load the victory dialog scene when the enemy named "Ender Dragon" is defeated.

#### Scenario: Fatal wrong answer
- **WHEN** a wrong answer reduces the player's hit points to 0 and the score is not a highscore
- **THEN** the message ends with "Du hast verloren." and the main menu button is shown

#### Scenario: Dragon defeated
- **WHEN** the Ender Dragon is answered correctly to defeat
- **THEN** the victory dialog scene is loaded

### Requirement: Score and difficulty
The system SHALL add points to the session score, update the highscore rank and emit a rank-change signal when it changes, forward the score to achievements, and add an achievement's bonus to the score when it is unlocked. Reset SHALL return score, correct answers, rank, display state, spawn point (START) and world seed to defaults.

#### Scenario: Achievement bonus
- **WHEN** an achievement with a bonus greater than 0 is unlocked
- **THEN** the bonus is added to the score

#### Scenario: Reset
- **WHEN** the session is reset
- **THEN** score is 0 and spawn point is START
