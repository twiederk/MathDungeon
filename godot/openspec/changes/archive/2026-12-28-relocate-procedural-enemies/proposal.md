# Proposal

## Why

Enemy code and assets are split between `res://procedural/enemies` and `res://enemies`. Consolidating them makes related resources easier to find and maintain.

## What Changes

- Move the contents of `res://procedural/enemies` into `res://enemies`, preserving the goblin and slime subdirectories and existing destination content.
- Update active resource references, tests, enemy documentation, and the dungeon specification's affected paths.
- Preserve enemy behavior, loot, resource identities, and gameplay.

Out of scope: balancing or gameplay changes, renaming enemy assets, moving other procedural content, and rewriting archived change records.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-dungeon`: Update the specified goblin sprite and asset-directory paths to their new location without changing behavior or naming rules.

## Impact

Affected areas include enemy scripts, scenes, stats, sprites, shader and import metadata; procedural enemy generation; tests; and enemy documentation. No dependencies are added.
