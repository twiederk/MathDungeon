# Proposal

## Why

The hand-authored classic levels and their classic-only assets are no longer part of the planned game direction. Removing that content and its obsolete tests will reduce maintenance while preserving the procedural game and the shared systems it still uses.

## What Changes

- Remove the classic `overworld`, `nether`, `ancient_city`, and `end` scenes and classic-only resources and tests.
- Remove classic-only files from `animals/`, `characters/`, `companions/`, `enemies/`, `items/`, and `locations/`, retaining resources still used by the procedural game.
- Relocate the item/enemy scripts still referenced by `procedural/items/` or `procedural/enemies/` into their corresponding procedural folders, updating every resource reference.
- Keep procedural gameplay, shared character/inventory/companion behavior, and highscore behavior intact.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `classic-world`: Retire classic-only world transitions and authored-level behavior while preserving shared session and procedural-world behavior.

## Impact

Affected areas include the four scenes under `classic/`, classic-only assets in the six named top-level folders, scripts and resource references shared by `procedural/items/` and `procedural/enemies/`, and GUT tests that exercise only retired classic content. Root folders that still contain procedural dependencies will remain; deleting them wholesale is out of scope for this classic-only cleanup.

## Out of Scope

- Removing or redesigning procedural gameplay or shared character, inventory, companion, item, and enemy behavior.
- Migrating every remaining resource out of the six top-level folders.
- Changing user-facing German text or unrelated persistence and highscore behavior.
