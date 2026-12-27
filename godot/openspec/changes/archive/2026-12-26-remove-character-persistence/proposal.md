# Proposal

## Why

The procedural game starts a fresh character for each run, but still reads and writes classic character files. Removing that persistence is a self-contained first step toward retiring the classic game.

## What Changes

- **BREAKING** Stop saving, loading, listing, or creating character save files. Existing files are left untouched and are no longer used.
- Keep an in-memory current character available at startup and start each procedural run with a fresh "Spieler" and knife.
- Keep the currently unreachable character creation dialog functional in memory until its later removal; it no longer allocates persistent ids.
- Remove obsolete save tests and update mixed tests; preserve highscore persistence and procedural gameplay.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `save-load`: Remove character persistence while retaining highscore persistence.
- `character-inventory`: Character initialization, creation and stat changes no longer depend on saved state or persistent ids.
- `game-ui-menus`: The legacy creation dialog creates only an in-memory character.
- `companions`: Companion pickup no longer saves the character.

## Impact

Character and inventory callers, character manager, start menu, legacy creation dialog, SaveManager autoload, and related GUT tests are affected. Highscore files and existing character files must not be deleted. No new dependencies or German UI text are planned.

## Out of Scope

Deleting classic world scenes or asset folders, relocating shared procedural resources, removing companions or the creation dialog, changing dungeon behavior, and implementing the separate procedural overworld. Those cleanups follow in separate changes.
