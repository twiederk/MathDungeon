# Tasks

## 1. Simplify the menu

- [x] 1.1 Update the start-menu scene and script together: remove the classic start, difficulty, game-mode, new-character and switch-character controls, their connections and handlers, and the character widget; retain the German labels "Generisches Spiel starten", "Bestenliste" and "Beenden". Verify the menu loads with procedural start focused and character reload/healing intact.
- [x] 1.2 Set normal difficulty and normal game mode before procedural startup while retaining session and achievement reset, fresh character creation and the existing failure path. Check the current `add-procedural-overworld` status and preserve the applicable procedural destination.
- [x] 1.3 Replace obsolete menu tests with focused GUT tests for the remaining controls and focus, absent controls, normal settings even after non-normal values, successful procedural startup and generation failure; use Arrange-Act-Assert with exactly one act statement and run the focused tests.

## 2. Integration verification

- [x] 2.1 Smoke-test opening the menu, starting a procedural run, returning to the menu, opening highscores and quitting; confirm no missing-node or signal errors and no character save files are deleted.
