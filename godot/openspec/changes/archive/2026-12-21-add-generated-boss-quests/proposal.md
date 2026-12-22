# Proposal

## Why

Procedural floors can contain BOSS-category enemies, but the quest log does not currently reflect which bosses a run actually generates. Adding run-long objectives for generated bosses will connect dungeon progression to the quest and achievement rewards.

## What Changes

- Add one quest and linked achievement for each BOSS-category enemy in a generated procedural floor, accumulating those objectives across the run and retaining completed objectives when revisiting floors.
- When a generated boss is defeated, award an achievement bonus of 400 + (100 × the boss's level), in addition to the enemy's normal score.
- Clear generated boss objectives when a new run starts.
- Out of scope: changing boss selection, ordinary enemy scoring, or quests for non-boss enemies and fixed-world locations.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `quests-achievements`: Add generated boss quests and per-boss achievement rewards to the run's quest log.

## Impact

- Affects achievement and quest tracking, the quest log display, procedural dungeon floor setup, and focused GUT tests.
- No new dependencies or public APIs.
