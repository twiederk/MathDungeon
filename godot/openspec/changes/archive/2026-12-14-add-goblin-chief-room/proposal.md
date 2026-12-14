# Proposal

## Why

Procedural floors currently contain only randomly selected encounters. A guaranteed Goblin Chief encounter gives floor 3 a recognizable challenge while retaining the generated layout.

## What Changes

- Reserve the largest eligible HARD-tier room on floor 3 for a prepared encounter, excluding both stairs rooms.
- Add a distinct Goblin Chief enemy using the existing `goblin_chief.png` sprite sheet and initially using the Goblin Boss combat statistics, exclusively in that room.
- Keep the existing Goblin Boss and its random spawning unchanged. Preserve seeded regeneration and defeated-enemy persistence for the chief.
- Exclude ordinary randomly generated enemies and items from the reserved room.
- Out of scope: authored floor plans, decorations, boss gates, additional prepared-room types, creation of new artwork, and new combat mechanics.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-dungeon`: Add a deterministic prepared encounter and its exception to ordinary room content placement.

## Impact

Dungeon generation, enemy resources, procedural enemy and item placement, and related GUT tests are affected. Existing procedural enemy persistence is reused; no new dependencies are needed.
