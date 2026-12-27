# Save and Load Specification

## Purpose
Persists player characters (and highscores) as local files so that character progress survives between sessions.

## Requirements

### Requirement: Character state is not persisted
The system SHALL keep character state in memory only. It SHALL NOT read, create, update, list, or delete character save files, including files left by earlier versions.

#### Scenario: Existing character file
- **WHEN** the application starts with an existing character save file
- **THEN** it leaves the file unchanged and does not load it

#### Scenario: Character changes during a run
- **WHEN** health, stats, equipment, goods or companions change
- **THEN** no character save file is created or modified

### Requirement: Highscore persistence
The system SHALL persist highscores separately from characters in "user://high_scores" and "user://high_scores_10min", written on every added score and read at startup.

#### Scenario: Restart
- **WHEN** the game is restarted after a score was added
- **THEN** the entry is still listed
