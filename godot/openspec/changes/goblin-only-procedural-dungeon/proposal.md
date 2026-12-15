# Proposal

## Why

Procedural floors currently mix slimes, skeletons, and goblins, while the desired dungeon identity is goblin-only. Filtering the existing roster would leave some floor tiers without eligible enemies, so the roster needs goblin variants spanning the existing level progression.

## What Changes

- Replace non-goblin enemies in the procedural random-spawn catalog with four melee goblin variants at levels 1, 3, 5, and 6. Keep the existing level-2 Goblin and level-4 Goblin Boss.
- Integrate distinct 32x32 pixel-art sprite sheets supplied for the new variants, with role-based visible equipment, combat stats, and loot.
- Keep current room tiers and spawn chances. Give weapon and armor loot independent, probabilistic drops, with lower chances for higher-value items.
- Change the floor-3 Goblin Chief's guaranteed reward from the Eisschwert to a Schwert, while preserving the prepared-room encounter and the Chief's other behavior.
- Keep dungeon layout, stairs, random item placement, and generated-content persistence unchanged.
- Out of scope: creating the sprite artwork, adding new item types or combat mechanics, changing the general item-level formula, adding a separate dungeon mode, or changing the classic world's enemy roster. The supplied sprite sheets are a prerequisite for implementation.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-dungeon`: Require a goblin-only random enemy roster with level coverage across existing room tiers, role-specific equipment and probabilistic loot, and the tier-appropriate floor-3 Chief reward.

## Impact

The change affects the procedural enemy catalog, new enemy scenes and stat resources, the Goblin Chief loot resource, and GUT tests for enemy pools, equipment drops, and floor-3 rewards. It does not change the generic loot-drop mechanism or add dependencies.
