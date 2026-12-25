# Design

## Context

`ProceduralGameSession` owns one active `Dungeon`; its plan holds floor seeds, boss metadata, quests, and cleared content. `DungeonGenerator` already derives depth from a supplied catalog, but `EnemyGenerator` uses the global goblin catalog for ordinary pools even when a different boss catalog is passed. See the proposal and specification for scope and behavior.

## Goals / Non-Goals

**Goals:** Reuse the current lazy generation, boss placement, quests, and per-floor persistence while isolating the two rosters.

**Non-Goals:** Changing layout rules, adding slime assets or bosses, or adding dungeon selection UI.

## Decisions

1. **Keep two plans and one active reference.** Populate `dungeons: Array[Dungeon]` with goblin and slime plans at run start, select one randomly, and retain the existing `dungeon` reference for active-session consumers. Reset both together. This avoids changing every quest and world call site; selecting a new plan on each floor would break persistence.
2. **Use a complete catalog per dungeon.** Define a slime catalog from the existing normal slime scenes and level-3 slime boss, keeping the goblin catalog intact. Pass the selected plan's catalog through floor generation into both ordinary pools and boss selection; calculate normal-level clamping from that same catalog. Merely switching the boss catalog would still spawn goblins as ordinary enemies.
3. **Keep plans lazy and catalog-driven.** Generate each plan's floor seeds and boss metadata at run start, but instantiate floor content only when that plan is visited. Derive depth from each catalog's highest boss, rather than hardcoding 3 or 7. Quest and planned-boss registration must use only the selected plan.
4. **Preserve deterministic revisits.** Retain each active floor's seed and generated-content ordering, so remembered enemy and item indices continue to identify the same objects. Selection happens once per run, not during floor regeneration.

## Risks / Trade-offs

- **Global random state affects regeneration** -> Ensure catalog filtering and run selection do not introduce extra random calls during floor regeneration; test content signatures on revisit for both rosters.
- **Wrong roster leaks through defaults** -> Exercise ordinary enemy pools and bosses with each catalog, including final-floor behavior.
- **Both plans register progress or achievements** -> Register quests and bosses exclusively from the active `dungeon`; test both selection outcomes.
- **Selection tests become flaky** -> Control the selection in tests or test selection logic with injected deterministic inputs rather than relying on repeated random trials.

## Migration Plan

First make enemy generation catalog-aware while preserving the goblin default and runnable behavior. Then create and select both plans, and test the selected dungeon end to end. Rollback consists of reverting the change; no persistent data migration is planned.
