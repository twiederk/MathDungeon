# Game UI and Menus Spec Delta

## MODIFIED Requirements

### Requirement: Starting a game
The system SHALL start a procedural run with a new generic character when "Generisches Spiel starten" is pressed, resetting the session and achievements. The run SHALL use normal difficulty and normal game mode and open the procedural overworld.

#### Scenario: Classic start
- **WHEN** the start menu opens
- **THEN** no classic start button is available

#### Scenario: Procedural start
- **WHEN** "Generisches Spiel starten" is pressed and dungeon generation succeeds
- **THEN** score and achievements are reset, a new generic character is active, and the procedural overworld loads with normal difficulty and normal game mode

#### Scenario: Dungeon generation fails
- **WHEN** "Generisches Spiel starten" is pressed and dungeon generation fails
- **THEN** the start menu remains open and no game world is entered
