# Design

## Context

See proposal.md for motivation and specs/quests-achievements/spec.md for the behavior contract. The dungeon generator creates floor configurations before any floor layout or enemy list exists. Boss quests are currently registered later, when a generated floor places its boss; the clear quest uses only the current floor's enemy count. Starting a procedural run resets achievement state before creating the dungeon plan. The quest panel has limited space and no scrolling.

## Goals / Non-Goals

**Goals:**
- Register a quest and achievement for every boss floor in the plan before the first floor is generated.
- Show one distinct clear quest per planned floor and all planned boss quests from run start, with all rows accessible.
- Link each later boss instance to its pre-created achievement using a stable floor identity.
- Preserve lazy floor generation, each floor's progress across visits, and existing boss defeat and reward behavior.

**Non-Goals:**
- Generating floor layouts, ordinary enemies, or items during dungeon planning.
- Changing boss placement, reward amounts, or classic quests.
- Supporting multiple planned bosses on one floor; the current generator selects at most one boss for each boss level.

## Decisions

### Keep boss quest metadata with the dungeon plan

The plan should identify each boss floor and carry the metadata needed to create its quest, such as the boss level and display name. Build this metadata from the same boss roster used for floor generation. This does not require generating room layouts or random encounters.

Alternatives:
- Generate every floor to discover its boss: rejected because it defeats on-demand generation and consumes world-generation work before a floor is visited.
- Leave quest creation in floor placement: rejected because it preserves the current delayed visibility.

### Use a stable floor-based achievement identity

Use the planned boss floor as the identity for its quest and achievement, rather than the generated-enemy array position. When a floor is materialized, assign the matching pre-created achievement identity to its boss. Since the current generator selects at most one boss per floor, the floor uniquely identifies the planned boss.

Alternative:
- Retain the generated-enemy index: rejected because that index is only known after generating the floor's enemies and is not suitable for pre-creating the quest.

### Keep runtime quest and completion ownership in AchievementManager

After run-start reset and dungeon-plan creation, register each planned boss quest and achievement in the existing run-scoped achievement state. The quest log can continue reading that collection; with all planned entries registered, they are visible immediately. Boss defeat continues to unlock the linked achievement, and revisiting a floor reuses the same identity rather than adding another quest or reward.

### Track floor quests independently

Create one clear quest per planned floor with a stable floor identity and German text that distinguishes the floor. Store whether the floor has been generated and its total generated enemy count separately from its cleared enemy identities. An ungenerated floor has an unknown total, remains open, and has no progress count. On generation, record the total, including zero; a generated empty floor is complete. For visited floors, derive progress from that floor's cleared enemies and recorded total, including after leaving or revisiting.

Reset this state with the dungeon so a new run does not inherit old progress. Do not generate a floor merely to calculate its quest progress.

Alternative:
- Treat an unknown total as zero: rejected because the existing zero-target completion logic would incorrectly complete an unvisited floor.

### Keep the entire quest list accessible

Adapt the quest-log panel to accommodate lists larger than its available height, for example with scrolling. Preserve existing row and overlay behavior and verify that the first and last quest can be reached.

## Risks / Trade-offs

- Eagerly showing every planned boss quest reveals later boss names and floors early; this is intentional.
- If plan creation and floor generation use different boss rosters, the quest log could contain quests for bosses that never spawn. Use one shared roster source for both.
- Floor counts are unknown until generation; distinguishing unknown from a generated zero prevents premature completion while allowing an empty generated floor to complete.
- The existing fixed-height panel may not fit ten objectives; ensure every row is accessible without enlarging the game beyond its display.
- Achievement identifiers are run-scoped and reset at the start of a new run, so changing their format does not require saved-data migration.

## Implementation Phases

1. Add planned boss identity and display metadata to the dungeon plan, and verify planning does not generate floor content or register duplicate quests.
2. Register planned boss quests after run reset, link materialized bosses by stable floor identity, and verify immediate visibility, defeat rewards, and revisits.
3. Add per-floor clear quests and persistent generated-floor progress, then make the full list accessible; verify unvisited, generated, cleared, revisited, and reset states.
