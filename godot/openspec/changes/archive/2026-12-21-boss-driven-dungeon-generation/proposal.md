# Proposal

## Why

The procedural dungeon hardcodes a single boss encounter on floor 3 and has no final floor. Boss metadata should determine encounters and the dungeon's endpoint instead.

## What Changes

- Add a NORMAL/BOSS category to enemy stats, defaulting existing enemies to NORMAL; categorize the Goblin-König as a level-3 BOSS.
- Add level-5 and level-7 goblin bosses and a level-7 normal goblin, each with a new scene, stats and its own supplied sprite sheet.
- Document the goblin scene and sprite-sheet naming convention and rename the King scene and sprite sheet to `goblin_boss_3`.
- Make the enemy generator own the goblin catalog, boss-floor selection and boss-room placement. Normal random pools exclude bosses.
- Use the highest boss level as the final floor; its last room contains the final boss instead of down stairs. Earlier boss floors keep their accessible down stairs.
- Preserve seeded regeneration and per-run cleared state. Defeating the final boss does not automatically end the run; players leave using the existing exit.
- **BREAKING**: procedural runs can no longer descend beyond the highest boss floor.

Prerequisite: three distinct sprite sheets for the new goblins are available in `res://procedural/enemies/goblins` before their scenes are created. Existing goblin sprite sheets, scenes and stats are not substitutes.

Out of scope: creating or sourcing the artwork, special boss mechanics, mandatory boss gates, automatic victory screens, and rebalancing unrelated enemies.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `enemies-combat`: enemy stats include a category with a backward-compatible normal default.
- `procedural-dungeon`: catalog-driven boss encounters and a final floor without down stairs.

## Impact

Enemy stats and goblin scenes/resources, supplied sprite sheets, enemy and dungeon generators, procedural world stairs and navigation, and related GUT tests are affected.
