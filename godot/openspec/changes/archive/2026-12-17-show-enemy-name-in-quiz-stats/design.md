# Design

## Context

`StatsSheet` is shared by the player HUD and the quiz dialog's enemy stats. `ProcGenWorld` inherits `WorldLevel`, so both game modes use the same player-stats setup. `CharacterManager` currently uses a shared default-name constant for the classic and procedural characters. See the proposal and specs for the behavior being added.

## Goals / Non-Goals

**Goals:**

- Display the relevant character or enemy name in the shared stats sheet.
- Ensure every stats update supplies the name for its current subject.
- Give procedural standard characters a name independent of the classic default.

**Non-Goals:**

- Add a character-renaming flow for procedural runs.
- Change existing character save fields or migrate saved classic names.

## Decisions

- Make the name part of `StatsSheet.update_stats` rather than a separate presentation call. This keeps the name and stats updated together and avoids stale labels when the shared widget is reused.
- Pass `Character.display_name` from `WorldLevel` and `EnemyStats.name` from `QuizDialog`, keeping the widget independent of game mode and subject type.
- Use a separate procedural-name constant set to "Spieler". This changes the generated procedural character without changing the classic default name.

## Risks / Trade-offs

- A new required argument means every stats update caller must supply a name. Updating all callers and covering the player and quiz paths with GUT tests prevents omissions.

## Migration Plan

No save-data migration is needed. The existing display-name field is reused; classic saves retain their names, and newly created procedural standard characters use "Spieler".
