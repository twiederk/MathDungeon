# Proposal

## Why

The game now has only procedural runs, but their state is still held in a separate `ProceduralGameSession` behind `GameSession`. Merging the two removes that obsolete separation.

## What Changes

- Move procedural run state and behavior into the existing `GameSession` autoload and remove the separate session class and its UID sidecar.
- Update callers and tests that access the nested session or its constants, including tests that substitute an independent session.
- Preserve existing run, dungeon, progression, achievement, error, and reset behavior; retain existing `GameSession` entry points where they are still used.

Out of scope: changing gameplay, renaming unrelated procedural identifiers, modifying dungeon generation or loot, changing user-facing text, or rewriting archived changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This is a behavior-preserving internal refactor; existing specifications remain unchanged.

## Impact

The merge affects the `GameSession` autoload, dungeon and overworld code, quest tracking, and session, world, menu, and achievement GUT tests. No dependencies or save-data changes are intended.
