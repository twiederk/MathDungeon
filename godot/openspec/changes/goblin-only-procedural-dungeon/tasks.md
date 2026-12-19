# Tasks

## 1. Add standalone goblin variants

- [ ] 1.1 Integrate the supplied 32x32 sprite strips and create standalone scenes for the Scout, Soldier, Guard, Raider, Warlord, and King in `res://procedural/enemies/goblins/`; verify each scene imports and instantiates in a focused GUT test.
- [ ] 1.2 Add stats resources in the same folder with German display names, the existing Soldier and Chief combat stats for the Soldier and King respectively, and explicit loot chances; ensure the Guard has only a 20% armor drop and no weapon drop, and verify the variants with GUT using `godot/test.bat`.

## 2. Replace and relocate existing goblins

- [ ] 2.1 Move and rename the existing Goblin Boss scene, stats and image as `goblin_sword_plate_shield` in `res://procedural/enemies/goblins/`; display it as Goblin Gladiator, preserve its combat stats and 50% sword drop, update references, and verify its scene, art, name, and loot in GUT.
- [ ] 2.2 Replace references to the old Goblin and Chief scenes with the Soldier and King; remove their obsolete scenes, stats and images, and verify all replacement scenes load and no references to removed assets remain.

## 3. Switch procedural encounters and reward

- [ ] 3.1 Replace slime and skeleton entries in the random enemy catalog with the new goblins and retain the Gladiator at level 4; update GUT tests to verify only goblins are selectable, every room tier has an eligible goblin on floors 1 through 6 and after level clamping, and seeded generation remains deterministic.
- [ ] 3.2 Replace the floor-3 Chief with the King and give it a guaranteed Schwert while preserving the prepared-room behavior and Chief combat stats; add GUT assertions for the reward and verify the King remains excluded from random selection.
- [ ] 3.3 Run `godot/test.bat` from the repository root and inspect seeded floors 1, 3, 5, and 6 to verify the supplied art, encounter coverage, and reward progression work together.
