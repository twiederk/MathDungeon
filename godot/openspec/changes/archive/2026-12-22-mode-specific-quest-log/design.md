# Design

## Context

See `proposal.md` for motivation and `specs/quests-achievements/spec.md` for the required behavior. The same `QuestLogGui` scene is used by classic and procedural worlds. Its `QuestLog` currently owns a fixed classic quest array. `GameSession.game_mode` distinguishes normal from timed runs, not classic from procedural play; procedural floors already remember defeated generated enemies by floor and index.

## Goals / Non-Goals

**Goals:**
- Keep one quest-log UI while supplying objectives appropriate to the active game type.
- Derive procedural objectives from the current generated floor, not aggregate achievement progress.
- Detect boss objectives from the generated floor's actual boss content.

**Non-Goals:**
- Change achievement unlocking, scoring, or popup behavior.
- Change procedural floor generation, boss placement, or enemy persistence.

## Decisions

### Track classic versus procedural gameplay explicitly

Add a distinct run-type value to `GameSession`; do not reuse `game_mode`, which represents normal versus timed runs, or infer the run type from scene names. Set it when entering procedural gameplay and set the classic value on classic-game entry. Reset it to a documented default during session reset.

This keeps quest selection independent of scene layout and makes it straightforward to test. Configuring separate quest-log scenes was considered, but it would duplicate UI configuration across world scenes and leave mode selection implicit.

### Select mode-specific objective data behind the existing quest-log UI

Keep the existing seven classic quest definitions and their achievement-based status/progress unchanged. Have the quest log select classic objectives or procedural objectives using the explicit run type. The UI continues to render the selected objectives through the existing rows.

Procedural objectives are scoped to the current level: the floor-clear objective is complete when no generated enemies remain undefeated on that floor. Add a boss-defeat objective only when the generated floor contains a boss; its completion is based on that boss's defeated state. Do not use shared dungeon achievement progress to compute these statuses, since it accumulates clears across floors and also drives classic achievements.

Using generated content to detect a boss was preferred over hardcoding floor numbers because the boss catalog determines which floors contain bosses.

The `Quest` model owns title formatting through `get_title()`: achievement-linked quests append their formatted bonus, while procedural quests without an achievement return their title unchanged. `QuestRow` displays this result without branching on achievement metadata.

## Risks / Trade-offs

- [A run entry path may fail to set the run type] -> Set it at each classic/procedural entry point and cover both with focused GUT tests.
- [A previously defeated boss may not be present among spawned enemies when revisiting a floor] -> Determine objective completion from the floor's generated enemy identity and the existing per-floor defeated-index state, not only from currently spawned nodes.

## Migration Plan

No persisted quest data or save migration is needed. The classic quest list remains intact; switching the objective source is reversible by reverting the run-type selection and procedural objective provider.
