# Proposal

## Why

Dungeon entrances can currently be placed immediately beside the player's starting tile or close enough together to trigger another dungeon on return. Minimum separation gives the player room to explore and keeps entrances apart.

## What Changes

- In existing placement order, place each dungeon entrance on the nearest tile of its required terrain at least five Manhattan tiles from the seed-selected starting tile and every already placed entrance.
- Omit a dungeon entrance when its required terrain has no eligible tile, while continuing to consider subsequent entrances.
- Preserve deterministic placement and dungeon-return behavior.
- Out of scope: changing terrain generation, guaranteeing paths or dungeon availability, changing entrance interaction, and adding or changing player-visible text.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-overworld`: Require minimum distances from the initial start and other entrances, and select the nearest eligible terrain tile in placement order.

## Impact

- Overworld entrance placement in `world/overworld.gd` and focused GUT coverage in `test/test_ProceduralOverworld.gd`.
- Some seeds may place entrances farther away or omit an entrance that previously appeared nearby; no new dependencies or UI changes are expected.
