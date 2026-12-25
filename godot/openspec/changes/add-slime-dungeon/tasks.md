# Tasks

## 1. Catalog-aware floor generation

- [x] 1.1 Add the existing normal slime scenes and level-3 slime boss as a separate enemy catalog, retaining the current goblin default; verify with focused GUT tests that both catalogs contain the intended enemies and bosses.
- [x] 1.2 Pass the dungeon catalog through ordinary enemy pool selection and normal-level clamping as well as boss selection; verify with focused GUT tests that generated slime floors contain only slimes, goblin floors only goblins, and the slime boss ends floor 3 without down stairs.
- [x] 1.3 Add GUT revisit tests for both catalogs that compare regenerated content ordering and boss placement using the same floor seed; run the affected generator tests.

## 2. Run-level selection

- [x] 2.1 Create and reset both dungeon plans in `dungeons[]`, select one once per run, and retain the active `dungeon` reference; use deterministic GUT cases to verify both selection outcomes, plan depths, nonzero seeds, lazy generation, and reset behavior.
- [x] 2.2 Verify through focused GUT session and quest tests that floor configs, cleared enemies and items, floor quests, and planned boss achievements come only from the selected dungeon and remain stable across floor transitions.
- [x] 2.3 Run the affected dungeon generator, session, world, and quest GUT tests and verify existing goblin behavior remains intact.

All new GUT tests use Arrange-Act-Assert with exactly one statement in the act section.
