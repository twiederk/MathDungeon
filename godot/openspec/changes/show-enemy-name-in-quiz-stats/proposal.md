# Proposal

## Why

During a quiz encounter, players can see the enemy's health, damage, and armor but not its name. Showing the enemy name alongside these stats makes it clear which enemy they are facing.

## What Changes

- Show the encountered enemy's `EnemyStats.name` above the health meter in the quiz dialog's StatsSheet.
- Keep the player stats sheet unchanged; the enemy name is only displayed for the quiz encounter.
- Out of scope: changing enemy names, quiz behavior, or other enemy information.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `quiz-exercises`: Add the enemy name to the stats presented when a quiz dialog opens.

## Impact

- `gui/stats_sheet.tscn` and `gui/stats_sheet.gd`: provide an enemy-name label above the health meter.
- `quiz/quiz_dialog.gd`: provide the current enemy's name from `EnemyStats` when initializing the quiz stats.
- No dependency or public resource schema changes; `EnemyStats` already exposes `name`.
