# Proposal

## Why

Companions are no longer used in the current game, but their assets, runtime integration and UI remain. Removing this dependency chain avoids maintaining an obsolete feature.

## What Changes

- Remove companion scenes, scripts, pickup sounds, setup logic and companion-only tests.
- Remove companion state, damage bonuses, world hooks, sound bindings and UI references, including the visible "Begleiter:" row.
- Retire the companion capability and update related requirements while preserving unrelated gameplay and character information.

**Out of scope:** Replacing companions, rebalancing other equipment or combat, removing shared non-companion assets, and rewriting archived change records.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `companions`: Retire all companion behavior.
- `character-inventory`: Remove companion state, damage bonuses and displays.
- `classic-world`: Remove companion setup, interactions and pause handling.
- `game-ui-menus`: Remove companion display and sounds.
- `save-load`: Remove the obsolete companion example while preserving in-memory-only character state.

## Impact

The shared world level, procedural scenes, character model, character sheet and widget, sound resources, tests, and five specifications are affected.
