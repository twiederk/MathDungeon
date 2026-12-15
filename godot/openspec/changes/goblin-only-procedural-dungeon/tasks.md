# Tasks

## 1. Add standalone goblin variants

- [ ] 1.1 Integrate the four user-provided 32x32 sprite strips and create standalone scenes for the Scout, Guard, Raider, and Warlord; verify each scene imports and instantiates in a focused GUT test.
- [ ] 1.2 Add German-named stats resources with levels 1, 3, 5, and 6, role equipment, and explicit independent loot chances; add GUT coverage for the variants and verify it passes with `godot/test.bat`.

## 2. Switch procedural encounters and reward

- [ ] 2.1 Replace slime and skeleton entries in the random enemy catalog with the new goblins; update GUT tests to verify only goblins are selectable, every room tier has an eligible goblin on floors 1 through 6 and after level clamping, and seeded generation remains deterministic.
- [ ] 2.2 Change the floor-3 Goblin Chief's guaranteed loot to the Schwert while preserving its prepared-room behavior; add a GUT assertion for the reward and verify the Chief remains excluded from random selection.
- [ ] 2.3 Run `godot/test.bat` from the repository root and inspect seeded floors 1, 3, 5, and 6 to verify the supplied art, encounter coverage, and reward progression work together.
