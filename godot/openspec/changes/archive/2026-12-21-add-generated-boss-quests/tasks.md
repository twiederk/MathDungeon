# Tasks

## 1. Run-scoped Boss Objectives

- [x] 1.1 Add run-scoped boss quest and achievement records with stable per-floor enemy identities, and clear them on run reset; verify GUT tests cover idempotent registration and reset.
- [x] 1.2 Register objectives from each generated floor's full enemy list before filtering previously defeated enemies; verify GUT tests cover generated boss floors, floors without bosses, and no duplicates on revisits.

## 2. Achievement Rewards and Quest Log

- [x] 2.1 Unlock each generated boss's linked achievement on defeat with a bonus of `400 + (100 * EnemyStats.level)` exactly once; verify GUT tests at multiple levels confirm the bonus is added to normal enemy score without duplicate rewards.
- [x] 2.2 Include run-accumulated boss objectives in the quest log and display German boss-name-based titles, hints, and computed bonus points; verify GUT tests cover completion and revisit behavior, then run `godot/test_ING.bat` and confirm the full suite passes.
