# Proposal

## Why

Character portraits are no longer part of the current game, but their resources and references remain in the project. Removing them eliminates obsolete assets and dependencies.

## What Changes

- Remove the portrait images, catalog, resource scripts, and portrait-only tests.
- Remove portrait fields and references from character creation, the unused character widget, and remaining tests while preserving unrelated behavior.
- Update the character-inventory specification to remove portrait requirements.

**Out of scope:** Removing the entire character widget, changing other character or inventory behavior, and rewriting archived change records.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `character-inventory`: Remove portrait resolution and portrait display from the character contract.

## Impact

Character resources and management, the character widget, portrait assets and GUT tests are affected. The current character sheet and in-game stats remain unchanged.
