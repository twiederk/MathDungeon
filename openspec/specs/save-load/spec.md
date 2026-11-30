# Save and Load Specification

## Purpose
Persists player characters (and highscores) as local files so that character progress survives between sessions.

## Requirements

### Requirement: Character save location
The system SHALL store each character as a file "<id>.save" in "user://characters/", creating the directory when needed, and SHALL list available characters by the ids of files ending in ".save".

#### Scenario: Listing characters
- **WHEN** the directory contains "000.save" and "001.save"
- **THEN** the character ids "000" and "001" are returned

#### Scenario: No directory
- **WHEN** the directory does not exist
- **THEN** the list of ids is empty

### Requirement: Saved character data
The system SHALL save as JSON the character's id, display name, portrait id, maximum hit points, hit points, base damage, equipped weapon item id, base armor, equipped armor item id and companions. Goods (Eyes of Ender, lighter) and achievements are not saved.

#### Scenario: Round trip
- **WHEN** a character is saved and loaded again
- **THEN** name, portrait, hit points, damage, armor, equipped weapon, equipped armor and companions are restored

### Requirement: When saving happens
The system SHALL automatically save the current character whenever its hit points (while above 0), base damage, base armor, inventory or companions change, and when a character is created. A character without an id, or with 0 or fewer hit points, SHALL NOT be saved.

#### Scenario: Death
- **WHEN** a character's hit points drop to 0
- **THEN** the save file keeps the last state saved while hit points were above 0

#### Scenario: Companion gained
- **WHEN** a companion is added
- **THEN** the character is saved

### Requirement: Loading and defaults
The system SHALL load a character by id, make it the active character and report success; for a missing file or non-object JSON it SHALL report failure and leave the active character unchanged. Missing fields SHALL fall back to defaults: 5 max hit points, full hit points, base damage 1 (legacy "weapon_damage" accepted), base armor 0 (legacy "armor" accepted), portrait "000", no equipment, no companions. Hit points are clamped to 0..max; non-string companions are ignored.

#### Scenario: Missing file
- **WHEN** loading an id with no save file
- **THEN** loading reports failure

#### Scenario: Incomplete data
- **WHEN** the save file lacks hit_points
- **THEN** the character is loaded with full hit points

#### Scenario: Corrupt companions
- **WHEN** the companions field is not an array
- **THEN** the character has no companions

### Requirement: Default character
The system SHALL, at startup, create and save a default character (id "000", name "Steve", portrait "000") if no file for id "000" exists, and SHALL then load character "000" as the active character.

#### Scenario: First start
- **WHEN** the game starts without save files
- **THEN** a character "Steve" is created and active

### Requirement: Character selection and reload
The system SHALL reload the active character from its save file and restore it to full hit points when the start menu opens. "Character wechseln" SHALL load the next saved character in list order (wrapping around) and heal it. A character created in the creation dialog SHALL be saved with an unused 3-digit id and become active.

#### Scenario: Returning to the menu
- **WHEN** the start menu opens
- **THEN** the character is reloaded from disk and has full hit points

#### Scenario: Switching
- **WHEN** the last character in the list is active and the switch button is pressed
- **THEN** the first character becomes active

### Requirement: Generic mode character
The system SHALL start a generic (procedural) game with a freshly created character named "Steve" with id "rpg_default" and a starting knife, saved to its own file, leaving other characters unchanged.

#### Scenario: Generic game start
- **WHEN** a generic game is started
- **THEN** a new "rpg_default" character becomes the active character

### Requirement: Highscore persistence
The system SHALL persist highscores separately from characters in "user://high_scores" and "user://high_scores_10min", written on every added score and read at startup.

#### Scenario: Restart
- **WHEN** the game is restarted after a score was added
- **THEN** the entry is still listed
