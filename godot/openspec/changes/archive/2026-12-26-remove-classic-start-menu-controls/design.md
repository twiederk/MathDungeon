# Design

## Context

The start menu scene connects classic and procedural starts, configuration controls and character selection to `StartMenu`. Its ready handler reloads and heals the current saved character; procedural startup creates a fresh character. The session defaults to normal difficulty and normal mode, but these values can be changed in memory. See the proposal and specification deltas for scope and behavior.

## Goals / Non-Goals

**Goals:**
- Keep the game runnable and procedural startup reliable while removing the obsolete menu entry points.
- Avoid changing persistence or shared gameplay systems during this small first step.

**Non-Goals:**
- Delete classic content, save data or shared resources.
- Implement the separate procedural-overworld change.

## Decisions

1. Remove the specified nodes, signal connections and menu-only handlers together; focus the existing procedural start button. Keep the existing German labels for the three remaining buttons. Hiding controls instead would retain dead UI paths.
2. Set normal difficulty and normal game mode explicitly when starting a procedural run, before the existing startup logic. Relying on initial defaults alone could retain an earlier in-memory selection. Keep the failure path on the menu and preserve its existing error handling.
3. Keep menu reload and heal behavior and the existing procedural character initialization for now. Removing saving and loading here would expand the change into character lifecycle and data migration; a later change will remove character persistence without deleting files automatically.
4. Preserve the current procedural destination in this change. `add-procedural-overworld` independently proposes changing it; whichever change is applied second must reconcile the startup path and its tests instead of restoring the earlier destination.

## Risks / Trade-offs

- [Some inaccessible classic code and character saves remain temporarily] → Treat deletion and dependency relocation as follow-up changes, not part of this phase.
- [Obsolete signal connections or focus paths break the menu] → Update the scene and script atomically and test the instantiated menu and procedural launch.
- [The separate overworld proposal overlaps startup] → Review its latest artifacts when implementing either change and preserve the intended destination for the applied state.

## Migration Plan

1. Update the menu scene, script and focused tests together, retaining existing save infrastructure and leaving the game runnable.
2. Run focused GUT tests and a procedural-start smoke check. Roll back this change's menu edits if necessary; no user data migration or deletion is performed.
