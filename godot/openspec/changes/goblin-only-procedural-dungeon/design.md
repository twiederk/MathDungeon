# Design

## Context

`EnemyGenerator` selects scenes from a level-filtered catalog and already supports a reserved room. `DungeonGenerator` adds the Goblin Chief separately, and per-run persistence remembers generated enemies by their list positions. The King replaces the Chief in that encounter. Enemy scenes use the shared `Enemy` script and `EnemyStats`; loot entries are independent rolls. Item eligibility is calculated from weapon damage and armor value.

See the proposal for motivation and the spec delta for required behavior.

## Goals / Non-Goals

**Goals:**
- Keep the existing room-tier selection and encounter chances while ensuring every eligible tier has a goblin candidate.
- Reuse existing enemy, stats, and loot mechanisms for the new melee variants.
- Keep the prepared floor-3 encounter stable while replacing the Chief with the King and aligning its guaranteed reward with floor-3 item progression.

**Non-Goals:**
- Add ranged or magic behavior, new item types, or changes to the general item-level formula.
- Generate the sprite artwork or change procedural layout and item-placement logic.

## Decisions

1. **Replace the random enemy catalog.** Replace the level-2 Goblin with the Soldier, retain the level-4 Goblin Boss as the renamed Gladiator, remove slime and skeleton scenes from random selection, and add goblins at levels 1, 3, 5, and 6. The generator clamps effective enemy level to the highest catalog level, so the contiguous level-1-through-6 roster keeps eligible pools populated on later floors as well. The King replaces the Chief and remains outside the random catalog, appearing only in the prepared floor-3 room. Filtering the old catalog without adding variants was rejected because it would leave some level/tier combinations without goblin candidates.

2. **Use the shared enemy scene pattern.** Each new variant gets its own `EnemyStats` resource and scene using the existing enemy script, collision nodes, and `AnimatedSprite2D`. Put these in `res://procedural/enemies/goblins/`, alongside the supplied sprite strips. Move and rename the existing Boss scene, stats and image as `goblin_sword_plate_shield`, preserving its combat stats and loot as the Gladiator. Replace the old Goblin and Chief scenes with the Soldier and King, preserving their respective combat stats, update references, and remove their obsolete scenes, stats and images. No new behavior scripts are needed.

3. **Use a role-based equipment ladder.** The random roster and prepared-room King use the following visible equipment and 32x32 sprite sheets from `res://procedural/enemies/goblins/`:

   | Level | Variant | Display name | Weapon | Armor | File |
   |---:|---|---|---|---|---|
   | 1 | Scout | Goblin-Späher | Messer | None | goblin_knife.png |
   | 2 | Soldier | Goblin-Soldat | Dolch | None | goblin_dagger.png |
   | 3 | Guard | Goblin-Wache | Speer | Polsterrüstung | goblin_spear.png |
   | 4 | Gladiator | Goblin Gladiator | Schwert | Plattenrüstung, Schild | goblin_sword_plate_shield.png |
   | 4 | King (floor 3 only) | Goblin-König | Schwert | Umhang | goblin_king_red.png |
   | 5 | Raider | Goblin-Räuber | Schwert | Kettenrüstung | goblin_sword_chain_mail.png |
   | 6 | Warlord | Goblin-Kriegsherr | Eisschwert | Kettenrüstung | goblin_ice_sword_chain_mail.png |

   The Guard's spear and the King's cloak are visual equipment, not new item types. Enemy damage and armor stats remain independently tuned; visible equipment does not automatically set combat stats.

4. **Keep drop rolls independent and tier-conscious.** Use explicit probabilities because loot definitions otherwise default to a guaranteed drop. Initial rates are: Scout Messer 50%; Guard Polsterrüstung 20% with no weapon drop; Raider Schwert 30% and Kettenrüstung 20%; Warlord Eisschwert 20% and Kettenrüstung 10%. The Soldier keeps the existing Goblin's Dolch 50% drop, and the Gladiator keeps the Boss's Schwert 50% drop. Two successful rolls may produce both items. These are starting balance values and can be tuned without changing the loot system.

5. **Replace the Chief with the King.** Keep the Chief's room selection, combat stats, hard overrides, and persistence behavior; use the King's scene and set its guaranteed reward to the Schwert. The runtime formula gives the Schwert item level 4 and the Eisschwert item level 6, while floor 3's hard-tier item pool includes level 4 but not level 6. The item-set numbers in the existing item specification describe weapon damage and armor values, not these calculated item levels.

6. **Preserve seeded generation and run-state behavior.** The same updated build and level seed must still generate the same enemy and item sequence. No persistent-save migration is needed; start a new procedural run after updating so previous generated-enemy indices are not applied to the changed roster.

## Risks / Trade-offs

- **Replacing and relocating scenes leaves broken references** → Update references before removing old files and test the Gladiator and King's scenes and sprites.
- **Independent rolls can create double drops** → Keep the specified lower probabilities for higher-value items and check the resulting reward frequency in playtesting.
- **Existing in-progress run state refers to generated-list positions** → Require a fresh run after the roster update; do not change the persistence mechanism.
- **Exact combat stats need playtesting** → Use the current enemy progression and hard-stat override conventions, then tune the new resources without changing their levels or equipment tiers.

## Migration Plan

Integrate and validate the new standalone enemy scenes first, leaving the current catalog active. Then move the Gladiator assets and update references to the Soldier and King together before removing obsolete assets, so the game remains runnable. Switch the random catalog, configure the new loot and King reward, and run the focused GUT tests. No save migration is planned; a new procedural run resets per-run generated-content state. Rollback by reverting the scene/catalog/resource changes and starting a fresh run.
