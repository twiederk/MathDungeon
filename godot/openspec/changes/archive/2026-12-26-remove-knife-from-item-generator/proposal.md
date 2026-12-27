# Proposal

## Why

The procedural floor-item pool includes the level-1 knife even though procedural characters already start with one. Removing it from random room loot avoids repeatedly generating the starting weapon while retaining its other uses.

## What Changes

- Exclude the knife from every random procedural room-item pool, regardless of dungeon level or room tier.
- Update the pool tests and item-generation behavior contract to verify the knife is never selected as random room loot.
- Preserve the knife as the procedural character's starting weapon and as an independently configured enemy loot drop.

**Out of scope:** deleting or changing the knife resource, changing starting equipment or enemy drops, and adjusting item spawn chances or other pool eligibility.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `items-loot`: update the procedural item-pool behavior so the knife is excluded at all levels.

## Impact

- `procedural/item_generator.gd` and its pool tests in `test/test_DungeonGenerator.gd`.
- The `items-loot` behavior contract.
