# Proposal

## Why

The start menu now offers only procedural play, but classic quests and achievements remain intertwined with procedural progress and character signals. Removing those obsolete objectives is a bounded next step toward retiring classic content.

## What Changes

- **BREAKING** Remove the seven classic quests and classic-only achievements for Eyes of Ender, the lighter, the Ender Dragon, the Nether, the woodland mansion, the Nether fortress and four dungeons.
- Remove the "Dungeon-Meister" 2,000-point reward even though it currently can trigger during procedural play.
- Preserve procedural floor-clear quests, repeatable floor-clear rewards, generated boss quests and rewards, progress displays and achievement notifications.
- Remove the dedicated Eye of Ender and lighter character signals and their achievement wiring; retain health, damage and armor notifications used by the procedural HUD.
- Remove or update only tests for deleted classic behavior, retaining tests of shared and procedural behavior.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `quests-achievements`: Remove classic objectives and rewards while preserving procedural quest and achievement behavior.
- `character-inventory`: Remove dedicated classic-goods signals without changing inventory or HUD notifications.
- `classic-world`: Remove the obsolete requirement to track Nether visits as achievements.

## Impact

- Quest log, achievement manager, character and character-manager signals, the remaining classic portal and Nether callers, and related GUT tests.
- The active `add-procedural-overworld` proposal also changes quest and boss state; reconcile its overlapping requirements and tests when it is implemented.

## Out of Scope

- Deleting classic scenes and folders or relocating shared procedural resources and scripts; these require later changes.
- Removing character saving or loading, deleting existing save files, or changing highscore persistence.
- Removing procedural quest, achievement, floor-clear, boss, score, or HUD functionality.
