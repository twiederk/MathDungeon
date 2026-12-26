# Design

## Context

See proposal.md for motivation and the spec deltas for the retired behavior. The project entry flow is procedural, while several classic-named components remain dependencies of the procedural world.

## Goals / Non-Goals

**Goals:**
- Remove the unreachable character-creation feature and its exclusively used resource chain.
- Remove unreferenced classic-only scenes, scripts, tileset art, and badge art.
- Keep the procedural project importable and preserve all shared runtime dependencies.

**Non-Goals:**
- Reorganize or rename shared code merely because it resides under `classic/`.
- Change gameplay, save formats, or the procedural UI.

## Decisions

1. **Remove by reference closure, not by folder.** Delete the character-creation dialog and portrait-button scene/script, their image and feature-only tests, and the wooden-sword resource/art chain used only by that dialog. Delete the classic-player/world/title scripts and scenes, the unused classic tileset and its world/lava textures, and the six obsolete badge images with their import metadata.
2. **Preserve shared components.** Keep `classic/world_level.gd`, `classic/map_borders.tscn`, and `classic/player.gd`: procedural gameplay inherits `WorldLevel`, instances the map borders, and derives `RPGPlayer` from `Player`. Keep the shared item infrastructure, sound autoload and pickup sounds, and portrait catalogue; these remain outside the removed dependency closure.
3. **Remove feature-only tests, retain shared coverage.** Delete the character-creation test file and its creation-specific `CharacterManager` test. Keep tests for the character manager's procedural behavior, the portrait catalogue, and `WorldLevel`/procedural HUD behavior.
4. **Treat metadata with its resource.** Remove tracked `.import` and `.uid` sidecars only when their corresponding deleted asset/script is removed. Let Godot regenerate import state; do not hand-edit generated `.godot` cache data.
5. **Keep scope to the approved spec deltas.** Remove the creation requirements and classic-player-only movement behavior; retire only the trigger-based title banner requirement. The shared procedural world title remains supported.

## Risks / Trade-offs

- **A hidden path or UID reference survives the static audit** → Search tracked GDScript, scenes, resources, project settings, and tests for each deleted path/UID; then run a headless Godot editor import and the GUT suite.
- **A shared resource is mistaken for classic-only content** → Use the current procedural scene and inheritance/resource references as the source of truth; do not delete the shared components listed above.
- **Godot reports stale imports after removal** → Remove sidecars with deleted source assets and validate a clean import before accepting the change.

## Migration Plan

No player-save migration is needed: the removed flow does not write character saves, and the shipped game starts procedural play with a fresh standard character. If validation reveals an unintended dependency, restore the specific version-controlled resource and narrow the deletion rather than adding a runtime fallback.

## Open Questions

None.
