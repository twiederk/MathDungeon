# Design

## Context

Procedural floors are generated as the player enters them and retain deterministic enemy ordering on revisits. `ProcGenWorld` filters previously defeated enemies before placing them, while the achievement manager and game session survive floor transitions and reset for a new run. The quest log currently creates only its seven fixed quests. See the proposal and spec delta for the requested behavior.

## Goals / Non-Goals

**Goals:**
- Register one run-scoped quest and achievement for each generated BOSS enemy.
- Keep objective identity stable across floor regeneration and retain completed objectives until the run resets.
- Use the achievement bonus path so the existing score, popup, and quest-row displays receive the level-based value.

**Non-Goals:**
- Change dungeon generation, boss selection, base enemy score, or fixed-world quests.

## Decisions

- Register boss objectives while iterating the generated floor's complete enemy list, before skipping enemies already defeated in this run. Use a stable identity derived from the procedural level and generated enemy index; deduplicate registrations by that identity.
- Keep generated boss objectives and their achievement records in run-scoped achievement state. This survives scene changes, lets a revisited boss retain its completed quest, and gives the existing new-run reset a single lifecycle boundary.
- Compose the quest log from its existing fixed quests and the generated boss objectives. Give each linked achievement the boss's German display name and a bonus of `400 + (100 * level)`. On defeat, unlock that achievement once; the existing achievement-unlocked signal adds its bonus to score and feeds the popup.
- Preserve the generated achievement's bonus in its registry entry so the existing quest row displays the correct per-boss points. Use the existing badge fallback rather than adding assets.

## Risks / Trade-offs

- [Objective IDs collide if they do not distinguish generated bosses] -> Include both level and generated enemy index, and test registration again after a floor revisit.
- [Registering only placed enemies would lose completed objectives on revisits] -> Register from the full generated list before filtering cleared enemies.

## Migration Plan

No migration is required. Generated boss objectives exist only for the current run and are cleared when the game session resets.
