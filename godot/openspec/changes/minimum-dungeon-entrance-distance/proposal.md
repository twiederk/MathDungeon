# Proposal

## Why

Dungeon entrances can currently be placed immediately beside the player's starting tile. A minimum separation gives the player some space to explore before reaching a dungeon.

## What Changes

- Place each dungeon entrance on the nearest eligible tile of its required terrain at least five Manhattan tiles from the seed-selected starting tile.
- Omit a dungeon entrance when its required terrain has no eligible tile, while still placing any other eligible entrance.
- Preserve deterministic placement and dungeon-return behavior.
- Out of scope: changing terrain generation, guaranteeing paths or dungeon availability, changing entrance interaction, and adding or changing player-visible text.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-overworld`: Require a minimum entrance distance and select the nearest eligible terrain tile instead of the nearest terrain tile overall.

## Impact

- Overworld entrance placement in `world/overworld.gd` and focused GUT coverage in `test/test_ProceduralOverworld.gd`.
- Some seeds may place entrances farther away or omit an entrance that previously appeared nearby; no new dependencies or UI changes are expected.
