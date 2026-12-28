# Design

## Context

The procedural world scenes contain empty companion roots, yet their shared `WorldLevel` still initializes, connects and pauses companion code. The character model and active character sheet retain companion behavior. See the proposal and specification deltas for the intended removal.

## Goals / Non-Goals

**Goals:** Remove the complete companion dependency chain without breaking procedural world loading, other character stats, the character sheet or other sounds.

**Non-Goals:** Replace companion effects, change enemy behavior or remove shared infrastructure and assets unrelated to companions.

## Decisions

- Remove companion hooks and the empty scene roots together; keeping empty placeholders would preserve unnecessary dependencies. Retain player and enemy pause handling.
- Remove the character's companion list and wolf damage term, leaving base damage plus equipped weapon damage and the existing armor calculation and signals. Keep tests for these remaining calculations.
- Remove the "Begleiter:" row and its icon code from the active sheet, and remove companion counts from the unused character widget. Preserve goods icon helpers that still have callers.
- Delete the companion folder, setup script, UID/import sidecars, and companion sound bindings together. Keep the shared `enemies/creatures.png` asset unless separately requested for removal; it is outside the named companion folder.
- Retire all requirements in the `companions` capability using the change's retirement metadata. Replace the two requirements whose names or scenarios refer to companions with companion-free equivalents, while preserving their unrelated behavior.
- Keep archived change records as history. Remove companion-only tests and references in shared tests rather than deleting unrelated coverage.

## Risks / Trade-offs

- [Deleted classes or sound paths remain referenced] -> Search runtime code, scenes, paths and UIDs; import the project and run affected tests.
- [Shared level startup, pause behavior or character display regresses] -> Exercise both procedural worlds, stat calculations and the character sheet with focused GUT tests.
- [Companion retirement leaves an empty main spec] -> Use the retirement marker and verify the companion spec is removed during the later sync/archive workflow.

## Migration Plan

Make the related runtime, scene, sound, test and UI changes as one runnable phase, then verify the affected paths and full suite. Character saves are already not loaded, so no character migration is needed. Roll back the changes together if necessary.
