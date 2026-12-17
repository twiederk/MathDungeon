# Game UI and Menus Specification

## Purpose
Describes the menus and in-game overlays (start menu, character creation, pause menu, character sheet, health meter, stats) and the shared display state that controls which overlay is active.

## Requirements

### Requirement: Start menu
The system SHALL offer a start menu titled "Mathe Dungeon" with the buttons "Klassisches Spiel starten", "Generisches Spiel starten", difficulty, game mode, "Neuen Character erstellen", "Character wechseln", "Bestenliste" and "Beenden", with the focus on the start button. The character widget SHALL show name, health, damage, armor, wolf and allay counts and portrait of the active character.

#### Scenario: Opening
- **WHEN** the start menu opens
- **THEN** the active character's stats are shown and "Klassisches Spiel starten" has focus

#### Scenario: Quit
- **WHEN** "Beenden" is pressed
- **THEN** the application closes

### Requirement: Difficulty and game mode selection
The system SHALL toggle the difficulty between "Schwierigkeitsgrad: normal" and "Schwierigkeitsgrad: schwer", and the game mode between "Spielmodus: normal" and "Spielmodus: 10 min Lauf", on each press of the corresponding button, and the button text SHALL show the current choice.

#### Scenario: Toggle difficulty
- **WHEN** the difficulty button is pressed while on normal
- **THEN** the text becomes "Schwierigkeitsgrad: schwer"

### Requirement: Starting a game
The system SHALL reset the session and achievements and start the countdown (timed run only) when "Klassisches Spiel starten" opens the overworld, and SHALL additionally start a procedural run with a new generic character when "Generisches Spiel starten" opens the procedural world.

#### Scenario: Classic start
- **WHEN** "Klassisches Spiel starten" is pressed
- **THEN** score and achievements are reset and the overworld scene loads

### Requirement: Procedural standard character name
The system SHALL assign the procedural game's standard character the display name "Spieler".

#### Scenario: Procedural run starts
- **WHEN** a procedural run creates its standard character
- **THEN** the character's name is "Spieler"

### Requirement: Character creation dialog
The system SHALL let the player enter a name (trimmed, truncated to 16 characters) and choose a portrait from the catalogue (the default "000" is highlighted initially). Creating with an empty name SHALL show "Bitte einen Namen eingeben." (cleared on further typing) and not create a character. A successful creation SHALL equip a wooden sword, save the character, make it active and return to the start menu; cancel returns without creating.

#### Scenario: Empty name
- **WHEN** the player presses create with a blank name
- **THEN** the error message is shown and the dialog stays open

#### Scenario: Portrait selection
- **WHEN** the player selects another portrait
- **THEN** only that portrait is highlighted

### Requirement: Shared display state
The system SHALL track one active overlay state (none, quiz dialog, pause menu, quest log, character sheet) and consider the game simulation running only when it is "none". Changing the state SHALL notify all overlays so only the matching one is visible.

#### Scenario: Overlay opens
- **WHEN** the display state changes to the character sheet
- **THEN** simulation stops and only the character sheet is visible

### Requirement: Pause menu
The system SHALL toggle the pause menu with the pause action while in no overlay, quest log or character sheet, pausing the game tree; pressing it while the pause menu is open SHALL resume, and it SHALL be ignored during a quiz. The menu shows "Spiel pausiert" with "Spiel fortsetzen", "Spiel beenden" and "Programm verlassen", focusing the resume button.

#### Scenario: Pause and resume
- **WHEN** the pause action is pressed twice during play
- **THEN** the game is paused and then resumed

#### Scenario: Pause during quiz
- **WHEN** the pause action is pressed while a quiz dialog is open
- **THEN** nothing happens

### Requirement: Ending a game from the pause menu
The system SHALL, on "Spiel beenden", unpause and go to the score entry dialog if the current score qualifies as highscore, otherwise to the start screen; "Programm verlassen" SHALL close the application.

#### Scenario: No highscore
- **WHEN** "Spiel beenden" is pressed with a non-qualifying score
- **THEN** the start screen loads

### Requirement: Character sheet
The system SHALL toggle the character sheet with its action from no overlay or the quest log (and switch from the quest log to it), showing the character's name, health meter, "Schaden: N", "Rüstung: N", weapon and armor rows with icon and "Name (value)" (rows hidden when nothing is equipped), the goods with "xN" quantities and the companion icons for wolves and allays.

#### Scenario: Goods quantities
- **WHEN** the character has 3 Eyes of Ender and opens the sheet
- **THEN** the Eye of Ender icon is shown with "x3"

#### Scenario: No armor
- **WHEN** no armor is equipped
- **THEN** the armor row is hidden

### Requirement: Health meter and stats sheet
The system SHALL draw the health meter as a full bar of width hit points × 10 + 2 pixels over an empty bar of width max hit points × 10 + 2 pixels. The in-game stats sheet SHALL show the active character's name above the health meter, "Schaden: N" and "Rüstung: N", and update when the character's stats change.

#### Scenario: Character name in gameplay stats
- **WHEN** a classic or procedural game world is active
- **THEN** the active character's name is shown above the health meter in the in-game stats sheet

#### Scenario: Damage taken
- **WHEN** hit points are 3 of 5
- **THEN** the full bar is 32 pixels wide and the empty bar 52 pixels wide

### Requirement: Sounds and miscellaneous widgets
The system SHALL play sound effects (pickups, companions, hurt, death, victory, achievement, firework) through a pool of players, where a sound is skipped when all players are busy. A version widget SHALL show " Version: " followed by the project version, and the world level title SHALL show its text with a reveal animation and remove itself afterwards. In exported builds the start screen switches to fullscreen.

#### Scenario: Version display
- **WHEN** a menu with the version widget opens
- **THEN** the project's version number is shown
