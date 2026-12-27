# Design

## Context

`QuestLog` selects seven classic quests or procedural floor quests based on the run type. `AchievementManager` mixes classic achievement definitions and progress handlers with the repeatable dungeon-clear achievement and dynamically registered boss achievements. Character and character-manager signals forward classic goods changes to achievements; the remaining End portal also listens for Eye of Ender changes. See the proposal and specification deltas for the intended behavior.

## Goals / Non-Goals

**Goals:**
- Remove classic quest and achievement behavior without changing procedural floor, boss, score, notification or HUD behavior.
- Keep remaining scenes loadable until their separate removal, without retaining obsolete achievement hooks.

**Non-Goals:**
- Remove the classic world, goods, save system or procedural-overworld implementation.
- Delete tests that also cover retained procedural or shared behavior.

## Decisions

1. Keep procedural quest initialization, floor progress and boss linkage. In the remaining classic run state, initialize no classic quests rather than constructing the old seven. Keeping unused classic definitions would defeat the cleanup.
2. Keep the existing repeatable `dungeon` achievement, progress, location registration, bonus override, score propagation, recent badges and generated-boss logic. Remove classic achievement ids and their item, dragon, Nether and classic-location handlers, including `dungeon_4`; the fourth procedural floor receives only its ordinary clear reward. Replacing the shared achievement system would risk altering procedural rewards.
3. Remove dedicated Eye of Ender and lighter signals and forwarding from `Character` and `CharacterManager`, but retain the inventory's existing `changed` notification and the health, damage and armor signals. The still-present End portal can observe the current character's inventory changes to refresh its eye display and activation, preserving its existing contract without retaining classic-only character signals. Remove the obsolete Nether-visit call from the still-present Nether scene script.
4. Delete classic-only test cases and adapt mixed test files, preserving procedural coverage. Add focused regression cases for no classic quests or achievements, the fourth-floor score, retained boss/floor rewards, HUD updates and the remaining portal's inventory-driven refresh. Keep German procedural quest labels and achievement messages unchanged.
5. The separate `add-procedural-overworld` change modifies the same quest and boss paths. Reconcile its pending delta and tests when it is implemented; do not introduce its overworld or alter its intended dungeon isolation here.

## Risks / Trade-offs

- [The classic quest branch disappears before its scenes do] → Keep those scenes loadable and return an empty classic quest list; classic gameplay is no longer reachable through the start menu.
- [Shared achievement removal changes procedural scoring or boss rewards] → Preserve dungeon and boss paths and test repeatable clears, the fourth clear and boss duplicate tracking.
- [Removing the Eye of Ender signal breaks the still-present End portal] → Connect its refresh to the existing inventory notification and test the twelfth-eye activation.
- [Character saves or highscores change unintentionally] → Leave persistence untouched and run tests using isolated user data.

## Migration Plan

1. Remove classic quest/achievement wiring and update dependent callers and tests as one runnable phase; retain procedural functionality and existing German UI text.
2. Run focused GUT cases and the project test runner, then smoke-test a procedural run, quest display and floor/boss scoring. No saved data is migrated or deleted; roll back the code change if regression checks fail.
