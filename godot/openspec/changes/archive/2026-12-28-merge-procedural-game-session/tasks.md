# Tasks

## 1. Merge session ownership

- [x] 1.1 Move procedural state, constants, and progression logic into `GameSession`, update world and quest callers and affected tests together, and remove `procedural_game_session.gd` and its UID. Verify no active references to the removed class or nested member remain and Godot imports without script errors.
- [x] 1.2 Adapt session, world, menu, quest, and achievement test fixtures to isolate and restore merged singleton state and substituted generators. Preserve the existing behavioral checks, including the menu's simulated start-failure branch, without changing production failure semantics. Verify the affected GUT tests pass.

## 2. Integration verification

- [x] 2.1 Run `test_ING.bat` and verify the full GUT summary passes. Check that run start and reset, dungeon switching and floor transitions, boss quests, and remembered enemy and item progress remain covered.
