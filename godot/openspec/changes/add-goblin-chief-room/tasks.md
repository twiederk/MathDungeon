# Tasks

## 1. Chief resource

- [ ] 1.1 Add a distinct Goblin Chief scene using `res://procedural/enemies/goblin_chief.png` and a stats resource with German display text `Goblin-Häuptling`, initially matching the Goblin Boss combat stats, hard overrides and loot; verify it loads, uses the sprite sheet, and remains outside the random catalog with a focused GUT test.
- [ ] 1.2 Update the procedural enemy stats and loot documentation for the chief; verify its entries match the new resource.

## 2. Prepared room integration

- [ ] 2.1 Select the floor-3 HARD room by original room index and floor area, excluding stairs rooms and resolving ties deterministically; report a missing usable room. Verify selection, ties, other floors and the error case with focused GUT tests.
- [ ] 2.2 Reserve the room from random enemy and item placement, add the chief at the room center, and preserve the original room list and ordinary Goblin Boss catalog; verify exclusive spawning and center placement, including when the center is an entrance, with focused GUT tests.
- [ ] 2.3 Verify seeded regeneration, stable generated indices, and chief defeat persistence across floor transitions with focused dungeon-generator and procedural-world GUT tests, including preservation of other entities' state.

All new GUT tests use Arrange-Act-Assert comments and exactly one statement in the act section.
