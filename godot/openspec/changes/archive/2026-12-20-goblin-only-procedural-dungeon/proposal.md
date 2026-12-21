# Proposal

## Why

Procedural floors currently mix slimes, skeletons, and goblins, while the desired dungeon identity is goblin-only. Filtering the existing roster would leave some floor tiers without eligible enemies, so the roster needs goblin variants spanning the existing level progression.

## What Changes

- Replace non-goblin enemies in the procedural random-spawn catalog with goblin variants at levels 1 through 6. Replace the existing level-2 Goblin with the Soldier, and move and rename the level-4 Goblin Boss as the Gladiator.
- Create the new goblin scenes and stats resources in `res://procedural/enemies/goblins/`, alongside their 32x32 sprite sheets. Move and rename the Gladiator's existing scene, stats and image into that folder; remove the obsolete Goblin and Chief scenes, stats and images after updating references.
- Keep current room tiers and spawn chances. Give available weapon and armor loot independent, probabilistic drops, with lower chances for higher-value items. The Guard's spear is visual only and does not drop.
- Replace the floor-3 Goblin Chief with the King, retaining the Chief's combat stats and prepared-room encounter. Change its guaranteed reward from the Eisschwert to a Schwert; keep the King out of random encounters.
- Keep dungeon layout, stairs, random item placement, and generated-content persistence unchanged.
- Out of scope: creating the sprite artwork, adding new item types or combat mechanics, changing the general item-level formula, adding a separate dungeon mode, or changing the classic world's enemy roster.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-dungeon`: Require a goblin-only random enemy roster with level coverage across existing room tiers, role-specific equipment and probabilistic loot, and the tier-appropriate floor-3 King reward.

## Impact

The change affects the procedural enemy catalog, new and relocated enemy scenes, stat resources and images, references to replaced and relocated assets, and GUT tests for enemy pools, equipment drops, and floor-3 rewards. It does not change the generic loot-drop mechanism or add dependencies.
