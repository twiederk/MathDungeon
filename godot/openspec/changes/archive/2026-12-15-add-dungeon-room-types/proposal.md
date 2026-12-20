# Proposal

## Why

`DungeonGenerator` currently reserves a prepared room by passing its object reference to both content generators, while stairs rooms are excluded by their position in the room list. Giving each `Room` an explicit type makes these exclusions self-describing and lets placement depend on room metadata without changing generated dungeon behavior.

## What Changes

- Add a `Room` enum with `NORMAL`, `STAIRS`, and `BOSS` values, and default new rooms to `NORMAL`.
- Mark the first and last generated rooms as `STAIRS` and the floor-three Goblin Chief room as `BOSS`.
- Have enemy and item placement skip non-`NORMAL` rooms, removing the reserved-room argument from the placement call chain.
- Preserve existing layout, room ordering, tier calculations, spawn probabilities, and generated content behavior.
- Out of scope: changing encounters, loot, stairs placement, dungeon layout, or the separate goblin-only feature.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This is an implementation-only refactor with no spec-level behavior change; `.openspec.yaml` sets `skip_specs: true`.

## Impact

Affected code includes `procedural/room.gd`, `procedural/dungeon_generator.gd`, `procedural/enemy_generator.gd`, and `procedural/item_generator.gd`, with regression coverage in `test/test_DungeonGenerator.gd`. Placement method signatures change internally to read room types rather than accept a reserved room. Existing `procedural-dungeon` requirements remain unchanged.
