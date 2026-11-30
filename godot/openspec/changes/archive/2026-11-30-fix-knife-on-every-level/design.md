# Design

## Context

`ItemGenerator._get_item_pool_for_level` treats an item as available everywhere when `item.get_level() == GoodResource.LEVEL_ALL_DUNGEON_LEVELS` (0). `WeaponResource.get_level()` returns `damage * 2 - 2`, so the knife (damage 1) yields 0 and is treated as "all levels". The healing potion legitimately uses level 0. The same sentinel check is used in `_get_max_item_level()`.

## Goals / Non-Goals

**Goals:**
- The knife is only eligible on dungeon levels 1 and 2.
- Keep the "level 0 = all levels" rule for goods.

**Non-Goals:**
- Rebalancing weapons, armor or spawn chances.

## Decisions

**Clamp the weapon level to at least 1 in `WeaponResource.get_level()`.** The knife becomes level 1. With the existing tier rules (easy: level-1 and level, medium: level, hard: level and level+1) it is eligible on dungeon level 1 in every tier and on level 2 in easy rooms only, which matches the intent "levels 1 and 2". The fix is one line and the other weapons (levels 2, 4, 6, 8) are unchanged.

Alternative: leave `get_level()` alone and make the generator accept the "all levels" marker only for goods (`item.get_item_resource() is GoodResource`). Rejected: it spreads item-type knowledge into the generator and leaves a weapon returning the sentinel value, which would trip any other caller of `get_level()`.

**Armor is not changed.** Armor values start at 1 (level 2), so it cannot collide with 0.

## Risks / Trade-offs

- [Classic `Holzschwert` also has damage 1 and now has level 1 instead of 0] → Classic mode does not use item levels for generation; only the procedural `ItemGenerator` reads `get_level()`.
- [The knife can no longer appear from level 3] → Intended; the player starts with a knife, so later knives would never be an upgrade (equipping requires strictly greater damage).
