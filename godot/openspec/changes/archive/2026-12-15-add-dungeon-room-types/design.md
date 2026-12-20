# Design

## Context

See proposal.md - Why. `Branch.get_leaves()` returns generated `Room` instances in a stable order. `DungeonGenerator` currently excludes the first and last rooms through index ranges and excludes the floor-three prepared room by passing its object reference through both placement call chains. Room tier calculations and deterministic generation depend on the original leaf order.

## Goals / Non-Goals

**Goals:**
- Represent normal, stairs, and boss room roles directly on each `Room`.
- Make both content generators use that classification as their exclusion rule.
- Preserve room order, tier calculations, random-number consumption for eligible rooms, and seeded output.

**Non-Goals:**
- Change how room layout, stairs positions, encounter selection, spawn rates, or loot are determined.
- Generalize boss-room behavior beyond the current Goblin Chief encounter.
- Modify the separate goblin-only feature or its planned content changes.

## Decisions

### Store a typed enum on `Room`

Define a nested `Room.Type` enum with `NORMAL`, `STAIRS`, and `BOSS`, and initialize each new room's `type` property to `Room.Type.NORMAL`. This keeps the classification constrained to the supported roles and makes newly created rooms usable as ordinary rooms by default. A string field or separate boolean flags were rejected because they permit invalid or contradictory classifications.

### Assign special types before content placement

In `DungeonGenerator.generate_dungeon()`, mark the first and last leaves as `STAIRS` and, when `_select_prepared_room()` returns the floor-three Chief room, mark it `BOSS`. Continue to use the same selected room and original leaf indices for stair positions, Chief placement, and tier calculations.

### Filter by type in both generators

Have `EnemyGenerator.generate_enemies()` and `ItemGenerator.generate_items()` traverse leaves in their existing order and skip any room whose type is not `NORMAL` before calculating its tier or consuming spawn randomness. Remove the optional reserved-room argument from these methods and the corresponding `DungeonGenerator` wrappers. Retaining the index in the full leaf list preserves tier boundaries; checking the type before random rolls preserves the current random sequence for normal rooms.

Keeping endpoint exclusion by index while using types only for bosses was considered, but rejected because it would leave two different mechanisms for identifying rooms that cannot receive content.

### Verify the behavior at generation and placement boundaries

Update the existing dungeon-generator GUT tests to assert generated endpoint and Chief-room types, and to label special rooms explicitly when testing placement methods directly. Verify both generators skip `STAIRS` and `BOSS` rooms without a reserved-room argument, while seeded dungeon content remains deterministic.

## Risks / Trade-offs

- **A special room is left at the default type or marked after placement →** Assign all special types before invoking either content generator, and cover generated classifications in tests.
- **Changing iteration bounds shifts room tiers or random outcomes →** Traverse the complete leaf list in its existing order, retain original indices and denominator, and skip special rooms before spawn rolls.
- **A direct caller creates a dungeon tree without assigning endpoint types →** Keep room construction defaulting to `NORMAL`; callers responsible for special rooms must classify them before placement. Update direct placement tests to set up those classifications explicitly.

## Migration Plan

Rooms are runtime-generated and are not persisted, so no data migration is needed. Make the model addition, type assignments, generator signature changes, call-site updates, and focused regression tests in one coherent phase so the project remains runnable. Rollback consists of reverting that code-and-test change together.
