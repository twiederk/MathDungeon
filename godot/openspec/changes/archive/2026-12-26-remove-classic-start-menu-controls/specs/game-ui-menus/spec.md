# Spec Delta

## MODIFIED Requirements

### Requirement: Start menu
The system SHALL offer a start menu titled "Mathe Dungeon" with the buttons "Generisches Spiel starten", "Bestenliste" and "Beenden", with focus on "Generisches Spiel starten". It SHALL NOT display classic-game, difficulty, game-mode, character creation or character switching buttons, or the character widget.

#### Scenario: Opening
- **WHEN** the start menu opens
- **THEN** the procedural start button has focus and the removed controls and character widget are absent

#### Scenario: Quit
- **WHEN** "Beenden" is pressed
- **THEN** the application closes

#### Scenario: Highscores
- **WHEN** "Bestenliste" is pressed
- **THEN** the highscore screen opens

### Requirement: Starting a game
The system SHALL start a procedural run with a new generic character when "Generisches Spiel starten" is pressed, resetting the session and achievements. The run SHALL use normal difficulty and normal game mode.

#### Scenario: Classic start
- **WHEN** the start menu opens
- **THEN** no classic start button is available

#### Scenario: Procedural start
- **WHEN** "Generisches Spiel starten" is pressed and dungeon generation succeeds
- **THEN** score and achievements are reset, a new generic character is active and the procedural world loads with normal difficulty and normal game mode

#### Scenario: Dungeon generation fails
- **WHEN** "Generisches Spiel starten" is pressed and dungeon generation fails
- **THEN** the start menu remains open and no game world is entered

## REMOVED Requirements

### Requirement: Difficulty and game mode selection
**Reason**: The start menu no longer offers difficulty or game-mode controls.
**Migration**: Procedural games started from the menu use normal difficulty and normal game mode.
