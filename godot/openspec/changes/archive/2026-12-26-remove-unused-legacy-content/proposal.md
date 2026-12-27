# Proposal

## Why

The current game starts directly in procedural gameplay, but it still contains an unreachable character-creation flow and a disconnected classic-mode code/resource cluster. Removing those leftovers and their stale contracts will make the shipped game's capabilities clearer and reduce maintenance without changing the active procedural experience.

## What Changes

- Remove the unreachable character-creation dialog, its portrait-button UI and header art, and tests that exist solely for that flow.
- Remove resources made orphaned by that UI: the wooden sword resource, its atlas texture, and the texture atlas used only by it.
- Remove the disconnected classic-only player/world/title code and scenes, together with the unused classic tileset and its world/lava textures.
- Remove the six unused classic-achievement badge images for Nether fortress, woodland mansion, Ender Dragon, Eyes of Ender, lighter, and Nether.
- Update the UI, character, and world specifications to remove retired character-creation and classic-player/world behavior while retaining requirements still implemented by procedural gameplay.
- Preserve shared components and resources that remain in the procedural runtime, including `WorldLevel`, the base player, map borders, item infrastructure, portraits, and shared sound effects.

**Out of scope:** changing procedural gameplay, removing the shared `WorldLevel` implementation or its current HUD/title behavior, removing shared item or sound infrastructure, or deleting the remaining portrait catalogue.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `game-ui-menus`: remove the obsolete character-creation dialog contract; retain the current procedural start-menu behavior.
- `character-inventory`: remove character creation and classic-player-specific portrait/movement behavior; retain the procedural character and inventory contracts.
- `classic-world`: remove unsupported classic-only world and title-trigger behavior while preserving shared world-level behavior still used by procedural play.

## Impact

- Affected areas: `gui/`, `characters/`, `items/`, `classic/`, `quests/badges/`, and character/UI tests.
- Update the three listed OpenSpec capabilities to match the retained runtime behavior.
- Verify the project still imports and the GUT suite passes; retain coverage for shared `WorldLevel` and procedural behavior.
