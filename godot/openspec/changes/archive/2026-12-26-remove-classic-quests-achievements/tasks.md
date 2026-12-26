# Tasks

## 1. Remove classic objectives

- [x] 1.1 Remove the seven classic quest definitions and classic achievement ids and event handlers, including the 2,000-point `dungeon_4` reward; remove the Nether scene's obsolete achievement call. Keep the remaining classic quest list empty and its scenes loadable. Verify no removed achievement is unlocked by classic goods, dragon or Nether events.
- [x] 1.2 Preserve repeatable dungeon clears, split-based bonuses, score tracking, generated boss achievements, recent badges and procedural quest progress; retain existing German quest and achievement text. Update mixed quest, achievement and start-menu tests and remove only classic-specific cases. Add GUT regression coverage for four clears without the extra 2,000 points, repeatable floor bonuses, boss rewards and no classic quests; use Arrange-Act-Assert with one act statement and run the affected tests.

## 2. Remove classic-only signals

- [x] 2.1 Remove Eye of Ender and lighter signal forwarding from the character and character manager while retaining inventory notifications and health, damage and armor HUD signals. Update the remaining End portal to refresh from inventory changes and remove obsolete signal tests; add focused GUT cases for portal activation at twelve eyes and procedural HUD updates, then run the affected tests.

## 3. Integration verification

- [x] 3.1 Check the current `add-procedural-overworld` change for overlapping quest and boss work; verify this change has not implemented or broken its intended future dungeon isolation.
- [x] 3.2 Run `test_ING.bat` with isolated user data and smoke-test procedural quest display, floor and boss rewards, and normal menu flow; verify no character saves or highscores are deleted.
