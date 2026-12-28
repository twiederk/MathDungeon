# Game UI and Menus Spec Delta

## MODIFIED Requirements

### Requirement: Character sheet
The system SHALL toggle the character sheet with its action from no overlay or the quest log (and switch from the quest log to it), showing the character's name, health meter, "Schaden: N", "Rüstung: N", weapon and armor rows with icon and "Name (value)" (rows hidden when nothing is equipped), and the goods with "xN" quantities. The sheet SHALL NOT show a "Begleiter:" row.

#### Scenario: Goods quantities
- **WHEN** the character has 3 Eyes of Ender and opens the sheet
- **THEN** the Eye of Ender icon is shown with "x3"

#### Scenario: No armor
- **WHEN** no armor is equipped
- **THEN** the armor row is hidden

#### Scenario: No companion row
- **WHEN** the character sheet opens
- **THEN** no "Begleiter:" row is displayed

### Requirement: Sounds and miscellaneous widgets
The system SHALL play sound effects (pickups, hurt, death, victory, achievement, firework) through a pool of players, where a sound is skipped when all players are busy. A version widget SHALL show " Version: " followed by the project version, and the world level title SHALL show its text with a reveal animation and remove itself afterwards. In exported builds the start screen switches to fullscreen.

#### Scenario: Version display
- **WHEN** a menu with the version widget opens
- **THEN** the project's version number is shown
