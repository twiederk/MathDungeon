# Proposal

## Why

The procedural dungeon hardcodes a single boss encounter on floor 3 and has no final floor. Boss metadata should determine encounters and the dungeon's endpoint instead.

## What Changes

- Add a NORMAL/BOSS category to enemy stats, defaulting existing enemies to NORMAL; categorize the Goblin-König as a level-3 BOSS.
- Add level-5 and level-7 goblin bosses and a level-7 normal goblin, reusing existing assets and combat patterns to keep the change small.
- Make the enemy generator own the goblin catalog, boss-floor selection and boss-room placement. Normal random pools exclude bosses.
- Use the highest boss level as the final floor; its last room contains the final boss instead of down stairs. Earlier boss floors keep their accessible down stairs.
- Preserve seeded regeneration and per-run cleared state. Defeating the final boss does not automatically end the run; players leave using the existing exit.
- **BREAKING**: procedural runs can no longer descend beyond the highest boss floor.

Out of scope: new artwork, special boss mechanics, mandatory boss gates, automatic victory screens, and rebalancing unrelated enemies.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `enemies-combat`: enemy stats include a category with a backward-compatible normal default.
- `procedural-dungeon`: catalog-driven boss encounters and a final floor without down stairs.

## Impact

Enemy stats and goblin scenes/resources, enemy and dungeon generators, procedural world stairs and navigation, and related GUT tests are affected. The existing completed but unarchived `goblin-only-procedural-dungeon` delta changes the same procedural specification; reconcile its Goblin King requirements when syncing these changes.
