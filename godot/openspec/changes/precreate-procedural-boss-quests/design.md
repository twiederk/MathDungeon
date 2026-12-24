# Design

## Context

See proposal.md for motivation and specs/quests-achievements/spec.md for the behavior contract. The dungeon generator creates floor configurations before any floor layout or enemy list exists. Boss quests are currently registered later, when a generated floor places its boss, and the quest log reads the run-wide generated quest list. Starting a procedural run resets achievement state before creating the dungeon plan.

## Goals / Non-Goals

**Goals:**
- Register a quest and achievement for every boss floor in the plan before the first floor is generated.
- Keep all planned boss quests visible in the quest log from run start.
- Link each later boss instance to its pre-created achievement using a stable floor identity.
- Preserve lazy floor generation and existing defeat, reward, and revisit behavior.

**Non-Goals:**
- Generating floor layouts, ordinary enemies, or items during dungeon planning.
- Changing the current-floor-clear quest, boss placement, reward amounts, or classic quests.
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

The floor-clear quest remains constructed from the currently generated floor's enemy count and is unaffected.

## Risks / Trade-offs

- Eagerly showing every planned boss quest reveals later boss names and floors early; this is intentional.
- If plan creation and floor generation use different boss rosters, the quest log could contain quests for bosses that never spawn. Use one shared roster source for both.
- Achievement identifiers are run-scoped and reset at the start of a new run, so changing their format does not require saved-data migration.

## Implementation Phases

1. Add planned boss identity and display metadata to the dungeon plan, and verify planning does not generate floor content or register duplicate quests.
2. Register all plan quests after run reset, link materialized bosses by stable floor identity, and verify immediate visibility, defeat rewards, and revisits with focused GUT tests.
