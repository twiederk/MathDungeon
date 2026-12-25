# Game UI and Menus Spec Delta

## MODIFIED Requirements

### Requirement: Starting a game
The system SHALL reset the session and achievements and start the countdown (timed run only) when "Klassisches Spiel starten" opens the overworld, and SHALL additionally start a procedural run with a new generic character when "Generisches Spiel starten" opens the procedural overworld.

#### Scenario: Classic start
- **WHEN** "Klassisches Spiel starten" is pressed
- **THEN** score and achievements are reset and the overworld scene loads

#### Scenario: Procedural start
- **WHEN** "Generisches Spiel starten" is pressed
- **THEN** a new procedural run and generic character are created
- **AND** the procedural overworld loads
- **AND** the countdown starts only in timed mode
