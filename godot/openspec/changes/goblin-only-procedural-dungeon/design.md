# Design

## Context

`EnemyGenerator` selects scenes from a level-filtered catalog and already supports a reserved room. `DungeonGenerator` adds the Goblin Chief separately, and per-run persistence remembers generated enemies by their list positions. Enemy scenes use the shared `Enemy` script and `EnemyStats`; loot entries are independent rolls. Item eligibility is calculated from weapon damage and armor value.

See the proposal for motivation and the spec delta for required behavior.

## Goals / Non-Goals

**Goals:**
- Keep the existing room-tier selection and encounter chances while ensuring every eligible tier has a goblin candidate.
- Reuse existing enemy, stats, and loot mechanisms for the new melee variants.
- Keep the floor-3 Chief encounter stable while aligning its guaranteed reward with floor-3 item progression.

**Non-Goals:**
- Add ranged or magic behavior, new item types, or changes to the general item-level formula.
- Generate the sprite artwork or change procedural layout and item-placement logic.

## Decisions

1. **Replace only the random enemy catalog.** Retain the level-2 Goblin and level-4 Goblin Boss, remove slime and skeleton scenes from random selection, and add goblins at levels 1, 3, 5, and 6. The generator clamps effective enemy level to the highest catalog level, so the contiguous level-1-through-6 roster keeps eligible pools populated on later floors as well. The Chief remains outside the random catalog and is still appended only in its prepared floor-3 room. Filtering the old catalog without adding variants was rejected because it would leave some level/tier combinations without goblin candidates.

2. **Use the shared enemy scene pattern.** Each new variant gets its own `EnemyStats` resource and scene using the existing enemy script, collision nodes, and `AnimatedSprite2D`. Integrate user-provided horizontal sprite strips with 32x32 frames and German display names; no new behavior scripts are needed.

3. **Use a role-based equipment ladder with existing items.** The new variants use the following visible equipment:

   | Level | Variant | Display name | Weapon | Armor |
   |---:|---|---|---|---|
   | 1 | Scout | Goblin-Späher | Messer | None |
   | 3 | Guard | Goblin-Wache | Dolch | Polsterrüstung |
   | 5 | Raider | Goblin-Räuber | Schwert | Kettenrüstung |
   | 6 | Warlord | Goblin-Kriegsherr | Eisschwert | Kettenrüstung |

   The Warlord's distinct supplied art differentiates its silhouette. Enemy damage and armor stats remain independently tuned; visible equipment does not automatically set combat stats.

4. **Keep drop rolls independent and tier-conscious.** Use explicit probabilities because loot definitions otherwise default to a guaranteed drop. Initial rates are: Scout Messer 50%; Guard Dolch 40% and Polsterrüstung 20%; Raider Schwert 30% and Kettenrüstung 20%; Warlord Eisschwert 20% and Kettenrüstung 10%. Two successful rolls may produce both items. These are starting balance values and can be tuned without changing the loot system.

5. **Replace only the Chief's guaranteed item.** Keep its room selection, scene, combat stats, and persistence unchanged; set its guaranteed reward to the Schwert. The runtime formula gives the Schwert item level 4 and the Eisschwert item level 6, while floor 3's hard-tier item pool includes level 4 but not level 6. The item-set numbers in the existing item specification describe weapon damage and armor values, not these calculated item levels.

6. **Preserve seeded generation and run-state behavior.** The same updated build and level seed must still generate the same enemy and item sequence. No persistent-save migration is needed; start a new procedural run after updating so previous generated-enemy indices are not applied to the changed roster.

## Risks / Trade-offs

- **Sprite sheets are not available at implementation time** → Treat the four supplied sheets as a prerequisite; do not substitute unrelated art or silently omit variants.
- **Independent rolls can create double drops** → Keep the specified lower probabilities for higher-value items and check the resulting reward frequency in playtesting.
- **Existing in-progress run state refers to generated-list positions** → Require a fresh run after the roster update; do not change the persistence mechanism.
- **Exact combat stats need playtesting** → Use the current enemy progression and hard-stat override conventions, then tune the new resources without changing their levels or equipment tiers.

## Migration Plan

Integrate and validate the four supplied sprite sheets and their standalone enemy scenes first, leaving the current catalog active so the game remains runnable. Then switch the random catalog, configure the new loot and Chief reward, and run the focused GUT tests. No save migration is planned; a new procedural run resets per-run generated-content state. Rollback by reverting the scene/catalog/resource changes and starting a fresh run.
