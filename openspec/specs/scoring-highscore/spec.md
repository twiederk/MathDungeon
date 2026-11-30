# Scoring and Highscore Specification

## Purpose
Keeps the player's score and correct-answer count during a run, ranks it against persistent per-mode highscore tables, and presents score, rank, remaining time and celebration effects.

## Requirements

### Requirement: Score accumulation
The system SHALL keep a session score and a correct-answer count, both starting at 0 on reset. Defeating an enemy SHALL add that enemy's score value, and each correct quiz answer SHALL increment the correct-answer count. Every score change SHALL notify the score display.

#### Scenario: Enemy defeated
- **WHEN** the player answers correctly and the enemy's hit points drop to 0
- **THEN** the enemy's score value is added to the score

#### Scenario: Reset
- **WHEN** a new game is started
- **THEN** score, correct answers and highscore rank are reset

### Requirement: Highscore tables per game mode
The system SHALL maintain separate highscore tables for the normal mode and the 10-minute timed run, each holding at most 10 entries sorted by descending score. Each entry SHALL have name, score, date (dd.mm.yyyy), difficulty ("normal" or "hard") and correct answers.

#### Scenario: Adding an entry
- **WHEN** a score is added in a mode
- **THEN** the entry is inserted in descending order, the list is cut to 10 entries and the update is announced

#### Scenario: Separate modes
- **WHEN** a score is added in timed-run mode
- **THEN** the normal-mode table is unchanged

### Requirement: Highscore qualification and rank
The system SHALL treat a score as a highscore when the table has fewer than 10 entries or the score is strictly higher than the 10th entry. The rank of a score SHALL be 1 plus the number of entries with a score greater than or equal to it (so ties rank below existing entries), and SHALL be "no rank" (0) when that exceeds 10.

#### Scenario: Empty table
- **WHEN** the table is empty
- **THEN** any score is a highscore with rank 1

#### Scenario: Full table
- **WHEN** the table has 10 entries and the score equals the 10th entry's score
- **THEN** the score is not a highscore and has no rank

### Requirement: Live rank tracking
The system SHALL recompute the current highscore rank after each score change and announce it whenever it changes. The rank widget SHALL show "N. Rang" for a ranked score and "Kein Bestwert" otherwise.

#### Scenario: Overtaking an entry
- **WHEN** the score rises above an existing entry's score
- **THEN** the rank is updated and the widget shows the new "N. Rang"

### Requirement: Persistence of highscores
The system SHALL save a mode's highscores as JSON to "user://high_scores" (normal) or "user://high_scores_10min" (timed run) every time a score is added, and SHALL load both files at startup. A missing, unreadable or non-array file SHALL result in an empty table.

#### Scenario: Missing file
- **WHEN** no highscore file exists at startup
- **THEN** the table for that mode is empty

### Requirement: Score entry dialog
The system SHALL, when the game ends with a highscore (game over, run end, leaving a procedural dungeon, or ending via the pause menu), show a dialog with "Dein Punktestand: N" and a name field limited to 10 characters. Submitting (button or Enter) a non-blank name SHALL store the score with the current difficulty and correct answers and open the highscore list; a blank name SHALL be ignored. Without a highscore the game goes to the start screen (or highscore list after a timed run).

#### Scenario: Valid name
- **WHEN** the player enters "Anna" and submits
- **THEN** the score is added with that name and the highscore list is shown

#### Scenario: Empty name
- **WHEN** the player submits a blank name
- **THEN** nothing is stored and the dialog stays open

### Requirement: Highscore list display
The system SHALL display the highscore list of the selected mode with rank, name, formatted score, correct answers (blank if 0), date and difficulty ("Normal"/"Schwer"). The list SHALL start on the current game mode, a mode button ("Bestenliste: normal" / "Bestenliste: 10 min Lauf") SHALL toggle between modes, an empty table SHALL show "Noch keine Einträge", and the back button SHALL return to the start screen.

#### Scenario: Toggle mode
- **WHEN** the mode button is pressed
- **THEN** the other mode's table and button label are shown

### Requirement: Score and timer widgets
The system SHALL show the score as "Punkte: " followed by the formatted number, updating on every change. In timed-run mode the countdown widget SHALL show "Zeit: m:ss" (seconds rounded up) and SHALL turn red below 60 seconds, otherwise white.

#### Scenario: Low time
- **WHEN** 59.2 seconds remain
- **THEN** the widget shows "Zeit: 1:00" in red

### Requirement: Timed run
The system SHALL start a countdown of 600 seconds when a game starts in timed-run mode, count down only while the simulation is running (no dialog or menu open), and when it reaches zero stop the run and end the game, going to the score entry if the score qualifies and to the highscore list otherwise. Normal mode has no countdown.

#### Scenario: Time expires
- **WHEN** the countdown reaches 0
- **THEN** the run ends and the score entry or highscore list is shown

### Requirement: Fireworks celebration
The system SHALL play the firework sound and emit all firework bursts whenever the highscore rank changes to a ranked value, and SHALL do nothing when the rank changes to "no rank".

#### Scenario: Entering the ranking
- **WHEN** the score first reaches a rank of 10 or better
- **THEN** fireworks and the firework sound play
