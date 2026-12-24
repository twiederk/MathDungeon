# Proposal

## Why

Procedural boss quests currently appear only after their floors are generated, so the quest log reveals objectives progressively even though the dungeon plan already knows its boss floors. Registering the planned boss quests when the dungeon is created makes the full run's objectives visible from the start without generating floor layouts or random encounters.

## What Changes

- Create and show one quest for every boss floor when a procedural dungeon plan is created.
- Give each planned boss quest a stable floor-based identity, and link the boss instance to that quest when its floor is generated.
- Preserve existing quest completion, reward, and revisit behavior.

Out of scope: generating floor layouts or ordinary enemies early, changing the current-floor-clear objective, changing boss placement or rewards, and changing classic quests.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `quests-achievements`: define when planned boss quests are created and shown, and how they remain linked to boss completion.

## Impact

Likely implementation touchpoints include the procedural dungeon plan and run-start flow, boss placement and registration, achievement/quest-log state, and focused GUT tests. No new dependencies are expected.
