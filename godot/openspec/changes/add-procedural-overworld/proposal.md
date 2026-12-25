# Proposal

## Why

Procedural runs currently select one dungeon at random and end when the player leaves it. A small overworld lets players choose between the goblin and slime dungeons and visit both in one run.

## What Changes

- Start procedural runs on a small, hand-built overworld with two fixed, distinguishable dungeon entrances.
- Walking into an entrance opens its corresponding dungeon; exiting the first floor returns to that entrance without ending the run or immediately re-entering.
- Keep each dungeon's progress, quests, and boss achievements distinct for the run; show no dungeon quests while on the overworld.
- Continue to finish a run through the existing pause menu, or when a timed run expires.

## Capabilities

### New Capabilities

- `procedural-overworld`: A fixed overworld, dungeon entrances, and travel between the overworld and dungeons.

### Modified Capabilities

- `procedural-dungeon`: Select a dungeon through its entrance and return to the overworld instead of ending the run on exit.
- `quests-achievements`: Scope procedural quest and boss-achievement identities to their dungeon and allow an empty overworld quest log.
- `game-ui-menus`: Start the procedural game on the overworld.

## Impact

- Procedural session startup, scene transitions, entrance scene, overworld, dungeon progress, quest log, boss achievements, and their GUT tests.
- No new dependencies. Existing classic gameplay and pause-menu ending remain unchanged.

## Out of Scope

- Procedural terrain or entrance-position generation, noise, additional dungeon types, and an overworld exit or completion mechanic.
- A general-purpose placement generator or other PirateGame systems. The fixed entrance scenes are a starting point for future generation.
- Persisting a procedural run across game starts.
