# Design

## Context

See the proposal for the motivation and scope. `ProceduralGameSession` owns two independently generated `Dungeon` plans, each already retaining its own floor seeds, enemy defeats, items, and floor quests. It currently chooses one randomly on startup. The start menu loads `ProcGenWorld` directly; its first-floor up stairs end the run. `WorldLevel` supplies shared player, UI, camera, and timer behavior.

Boss achievements currently use only the floor number as their identity, while `QuestLog` and `QuestLogGui` assume an active dungeon and display the globally registered boss quests. These assumptions must change for two selectable dungeons.

## Goals / Non-Goals

**Goals:**

- Reuse per-dungeon plans and existing world/UI behavior without introducing terrain generation.
- Keep the entrance scene reusable by a future placement system without implementing that system now.

**Non-Goals:**

- Redesigning combat, rewards, the classic overworld, or persistence between runs.
- Copying PirateGame's town logic or creating a general generation framework.

## Decisions

### Hand-place reusable entrances

Create a separate procedural overworld scene with a traversable, hand-built map and two instances of a `DungeonEntrance` scene. Like PirateGame's town, the entrance is an `Area2D` with a visual and collision shape; it carries a stable dungeon identity and emits an activation when the player enters. Distinguish the entrances with clear German labels or equivalent existing visuals. Use fixed authored positions now; a generator could instantiate the same scene later. Random placement was rejected because terrain generation and placement rules are not in scope.

Reuse shared `WorldLevel` facilities and required scene nodes for player, overlays, camera limits, and timer handling; keep the existing procedural dungeon scene separate. The overworld quest overlay must work without a dungeon floor.

### Select a plan at the entrance

Give each planned dungeon a stable identity within a run and associate each entrance explicitly with the matching plan rather than relying on a random selection or implicit array order. Startup creates both plans but selects neither. Entrance activation selects the matching plan, resets the current floor to 1 and spawn-at-end to false, then loads the existing dungeon scene. Starting a new run discards both plans as before. Invalid identities must report an error rather than entering the wrong dungeon.

The `Dungeon` objects remain alive for the run, so revisiting regenerates the same floor from its stored seed and reapplies that dungeon's own defeated-enemy and picked-up-item records. The current character, score, and timed-run countdown are not reset during transitions.

### Return to the matching entrance

First-floor up stairs transition to the overworld and retain the exiting dungeon identity as the arrival destination. Spawn at the matching entrance using the same ignore-until-exit pattern as procedural stairs; subsequent walking into it activates normally. Other stair transitions remain unchanged. The existing pause menu is the voluntary run-ending path; timer expiry keeps the existing timed ending.

### Scope quest and boss identity

Associate boss achievement and quest identities with both dungeon identity and floor. Register planned bosses for both plans without resetting achievements when switching dungeons, link generated bosses to the matching identity, and filter the quest log to the selected dungeon. The overworld shows an empty procedural log rather than raising a missing-floor error. This avoids floor-3 boss collisions and preserves completed quests and rewards across revisits. A single shared floor-keyed registry would mix progress; resetting it on entry would lose progress and rewards.

## Risks / Trade-offs

- [Scene changes restart the timer or character] -> Start them once from the menu, not during entrance or exit transitions; exercise timed and normal runs.
- [Returning overlaps the entrance] -> Suppress activation until the player exits the arrival area and re-enters.
- [Quest or boss state leaks between dungeons] -> Test both floor-3 bosses, per-dungeon floor progress, switching, and revisiting.
- [Shared UI assumes a dungeon floor or overworld tile bounds are empty] -> Give the overworld the required nodes and nonempty tile bounds; test the quest overlay and timer there.
- [A fixed map does not address future placement constraints] -> Keep the entrance independent of its position; defer candidate selection, terrain rules, spacing, and generation seeds.

## Migration Plan

1. Make boss identities and quest filtering dungeon-aware while retaining the current selectable-dungeon flow; keep the game runnable and test it.
2. Add the fixed overworld and entrance scene, then switch startup and first-floor exit together so all paths remain reachable; test the complete round trip.
3. Roll back the change as a unit if needed. No save-data migration is required because procedural plans and achievements are run-local.
