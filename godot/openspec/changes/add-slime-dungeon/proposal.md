# Proposal

## Why

Procedural runs currently always use the goblin dungeon. A slime dungeon adds variety while reusing the existing procedural generation and enemy assets.

## What Changes

- Create goblin and slime dungeon plans at the start of each procedural run and store them in `dungeons[]`.
- Randomly select one plan for the entire run, generating its floors and content on demand.
- Use the selected dungeon's enemy roster for both ordinary encounters and bosses.
- Preserve the existing seven-floor goblin dungeon; use the existing level-3 slime boss as the final boss of the three-floor slime dungeon.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-dungeon`: Add per-run dungeon selection and dungeon-specific enemy rosters and depth.

## Impact

Procedural session initialization, dungeon planning, enemy generation, and their GUT tests are affected. Existing quests and boss achievements must use the selected dungeon. No new player-facing text, enemy assets, dungeon themes, or additional bosses are in scope.
