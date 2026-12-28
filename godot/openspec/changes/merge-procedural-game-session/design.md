# Design

## Context

`GameSession` is an autoload whose nested `ProceduralGameSession` owns the dungeon generator, both plans, active dungeon, level, and spawn flag. `Dungeon` owns the remembered floor state. Production callers and GUT tests access the nested object directly; several tests replace it to isolate state. See the proposal for scope.

## Goals / Non-Goals

**Goals:**
- Keep one authoritative run state and preserve existing behavior and test coverage.
- Keep the autoload identity and unrelated scoring, signals, difficulty, and display behavior intact.

**Non-Goals:**
- Introduce a new session abstraction or change how dungeon plans are generated.
- Fix unrelated existing generation failures or alter their semantics.

## Decisions

1. Move the nested session's state, constants, and progression logic into `GameSession`; remove the nested instance and the obsolete class and UID. Update the world, quest, and test references to the merged owner. Keeping the separate object as a compatibility facade would retain the obsolete split.
2. Keep the existing `GameSession` methods used by callers and replace their forwarding with the corresponding logic. Preserve the order of achievement reset, progression reset, plan creation, and boss registration; preserve errors and return values. Avoid renaming unrelated procedural APIs merely because there is one game mode.
3. Migrate tests to exercise the merged session and explicitly reset or restore singleton state and substituted generators in fixtures. Preserve behavioral checks for separate dungeon progress, transitions, resets, boss quests, error cases, and start-menu behavior. The menu failure test currently substitutes a `ProceduralGameSession` returning false, even though its real `start_run()` currently returns true unconditionally; retain a controlled test of the menu's false-result branch without inventing new production failure behavior. Use a minimal test seam if needed rather than retaining the obsolete session class.
4. Land the merge, all direct caller and test updates, and class removal as one runnable phase. Reimport Godot, check for active references to the old class and nested member, and run the existing GUT suite.

## Risks / Trade-offs

- Singleton state can leak between tests -> restore changed state and injected generators and verify the full suite, not just isolated tests.
- Moving startup/reset logic could change sequencing or boss registrations -> preserve order and use the existing session and quest regression tests.
- Removing the injected session affects a simulated failure path -> retain the menu's observable false-result coverage without changing actual generation semantics.

## Migration Plan

Apply the state move and caller updates together, remove the old class and sidecar, then reimport and test. Roll back the related edits together if needed; no persisted data migration is planned.
