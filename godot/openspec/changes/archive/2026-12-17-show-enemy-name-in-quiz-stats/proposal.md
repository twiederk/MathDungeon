# Proposal

## Why

The in-game stats sheet and quiz dialog show health, damage and armor without consistently identifying the character or enemy. Showing the relevant name in both contexts helps players understand whose stats they are seeing.

## What Changes

- Show the active player's name above the health meter in classic and procedural gameplay, and show the encountered enemy's name in the quiz dialog.
- Name the procedural standard character "Spieler" while keeping the classic default character name unchanged.
- Out of scope: allowing players to rename the procedural standard character, changing enemy names, or changing quiz behavior.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `game-ui-menus`: Show the active character's name in the in-game stats sheet and define the procedural standard character's name.
- `quiz-exercises`: Show the encountered enemy's name in the quiz stats sheet.

## Impact

- `gui/stats_sheet.tscn` and `gui/stats_sheet.gd`: show the supplied character or enemy name above the health meter.
- `classic/world_level.gd` and `quiz/quiz_dialog.gd`: provide the current character or enemy name when updating stats.
- `characters/character_manager.gd`: assign "Spieler" to the procedural standard character without changing the classic default.
- No dependencies or save-data schema changes.
