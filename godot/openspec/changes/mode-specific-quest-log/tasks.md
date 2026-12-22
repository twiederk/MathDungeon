# Tasks

## 1. Track the active game type

- [ ] 1.1 Add an explicit classic/procedural run type to `GameSession`, set it on each game-entry path and reset it consistently; add GUT tests in `test_GameSession.gd` for classic start, procedural start, and reset.

## 2. Provide mode-specific quest objectives

- [ ] 2.1 Keep the existing classic quest set exclusive to classic gameplay and provide the procedural current-floor-clear and conditional boss objectives; add GUT tests for mode selection, boss-floor visibility, and floor-scoped completion, using Arrange-Act-Assert with a single statement in each act section.
- [ ] 2.2 Derive procedural objective status from the current floor's generated enemies and remembered defeated indices, including when revisiting a floor after defeating its boss; add focused GUT tests for remaining enemies, defeated bosses, and previously cleared floors.
- [ ] 2.3 Render the selected objectives in the existing quest-log overlay and add concise German titles/hints for procedural objectives; add focused UI coverage confirming classic rows remain unchanged and procedural rows exclude classic quests, then run `test.bat`.
