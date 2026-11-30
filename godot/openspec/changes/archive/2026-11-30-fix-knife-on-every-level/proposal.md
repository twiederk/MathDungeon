# Proposal

## Why

The weakest weapon, the knife (damage 1), appears on every dungeon level, even on deep levels where its damage is useless and a found knife is never an upgrade. The cause is that a weapon's level is `damage * 2 - 2`, which is `0` for damage 1, and `0` is also `GoodResource.LEVEL_ALL_DUNGEON_LEVELS`, the "available on every level" marker that `ItemGenerator` uses for goods such as the healing potion. The generator cannot tell the two apart.

## What Changes

- A weapon's level never drops below 1: `WeaponResource.get_level()` returns `max(1, damage * 2 - 2)`. The knife then has level 1 and is only eligible on dungeon levels 1 and 2 (level 1 in all room tiers, level 2 in easy rooms).
- Level `0` keeps meaning "all dungeon levels" and is reachable only through goods (the healing potion).
- Update the item pool tests that currently expect the knife on every level.

Out of scope: changing the knife's damage, the spawn chances, tier rules, armor levels, the classic item set, or any other item.

## Capabilities

### New Capabilities

### Modified Capabilities
- `items-loot`: the level of a weapon is at least 1 so that it can never equal the "all dungeon levels" marker.

## Impact

- `godot/items/weapon_resource.gd` (`get_level()`).
- `godot/test/test_ItemResource.gd` and `godot/test/test_DungeonGenerator.gd` (expected pools).
- Procedural item generation: the knife no longer shows up from level 3 on. Classic mode is not affected (it does not use the item level).
