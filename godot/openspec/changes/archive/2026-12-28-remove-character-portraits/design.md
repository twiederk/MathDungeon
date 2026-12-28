# Design

## Context

The character model preloads the portrait catalog, and the manager assigns its default ID. An uninstanced character widget also reads the portrait, while the active character sheet and stats do not. See the proposal and character-inventory delta for scope.

## Goals / Non-Goals

**Goals:** Remove the complete portrait dependency chain without disturbing other character behavior or leaving Godot resources referring to deleted files.

**Non-Goals:** Redesign the widget or change the active character sheet, stats, names, character IDs, or inventory.

## Decisions

- Remove the portrait model, catalog, assets, and their import and UID sidecars together with all live callers. Keeping a placeholder catalog would preserve an unsupported dependency.
- Keep the unused character widget's non-portrait content and remove only its portrait node and associated code. Deleting the entire widget would expand the cleanup beyond the agreed scope.
- Delete the portrait-only catalog test, but remove only portrait-specific setup and assertions from otherwise useful tests. Keep archived OpenSpec changes as historical records.
- Update the current character-inventory purpose separately from the delta because delta synchronization does not update an existing spec's purpose.

## Risks / Trade-offs

- [Dangling resource references or class names prevent Godot from loading] -> Search paths, UIDs, and portrait symbols outside archived records, then run the test suite.
- [Removing portrait setup accidentally changes character initialization] -> Retain and run character-manager and start-menu tests covering identity, health, and procedural startup.

## Migration Plan

In one runnable phase, remove the portrait dependency chain, update the affected tests, and revise the current spec's purpose. Verify the remaining behavior and delta. Roll back the change as a unit if needed; no persistent character data migration is expected.
