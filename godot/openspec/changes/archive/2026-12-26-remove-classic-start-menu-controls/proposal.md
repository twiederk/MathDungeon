# Proposal

## Why

The start menu still presents classic-game and character-selection options even though the game is moving to procedural play only. Simplifying the menu is the first independently runnable step toward removing the classic game.

## What Changes

- **BREAKING** Remove the classic start, difficulty, game-mode, character creation and character switching buttons, along with the character widget, from the start menu.
- Retain the procedural start, highscore and quit buttons; focus the procedural start button and start runs with normal difficulty and normal game mode.
- Preserve the existing procedural startup, highscore, quit and character persistence behavior for this intermediate step.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `game-ui-menus`: Simplify the start menu and make procedural play its only available start path.
- `save-load`: Remove the menu's character-switching requirement while retaining its current reload behavior for now.

## Impact

- Start-menu scene and script, related GUT tests, and menu and save/load specifications.
- The in-progress `add-procedural-overworld` change also modifies procedural startup; reconcile its start destination when that change is applied.

## Out of Scope

- Deleting classic scenes or folders and moving shared procedural assets and scripts; these require later changes.
- Removing character persistence or deleting existing character saves. A later change should remove character-save functionality; existing files are to be deleted manually, not automatically. Highscores are separate.
- Removing the character-creation dialog or underlying difficulty and timed-run systems.
