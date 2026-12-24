# Proposal

## Why

Procedural boss quests currently appear only after their floors are generated, and the log shows a clear objective only for the current floor. The dungeon plan makes it possible to show all floor-clear and boss objectives from the start without generating floor layouts or random encounters.

## What Changes

- Create and show one clear quest for each planned floor and one boss quest for every boss floor when a procedural dungeon is entered.
- Give each planned boss quest a stable floor-based identity, and link the boss instance to that quest when its floor is generated.
- Keep each floor quest open without a count until its floor is generated, then track its own progress across floor transitions.
- Make every quest accessible in the log while preserving boss completion, rewards, and revisit behavior.

Out of scope: generating floor layouts or ordinary enemies early, changing boss placement or rewards, and changing classic quests.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `quests-achievements`: show and track a clear quest for every planned floor and all planned boss quests, and keep the full quest list accessible.

## Impact

Likely implementation touchpoints include the procedural dungeon plan and run-start flow, per-floor progress state, boss placement and registration, the quest-log interface, and focused GUT tests. No new dependencies are expected.
