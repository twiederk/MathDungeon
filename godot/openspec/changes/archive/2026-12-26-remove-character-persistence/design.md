# Design

## Context

`SaveManager` only persists characters; `HighscoreManager` independently persists highscores. `CharacterManager` currently loads a default at startup and saves a fresh RPG character; stat and inventory changes also save. The start menu reloads and heals the current character. The unreachable creation dialog still calls the save API, and the procedural world uses the current character and shared world code. The separate `add-procedural-overworld` plan also assumes a single in-memory character throughout a run.

## Goals / Non-Goals

**Goals:** Keep a valid current character during startup, menu and gameplay; remove disk persistence without breaking the procedural run or the still-loadable classic scenes.

**Non-Goals:** Delete classic content, redesign the character model, migrate old files, or change highscore storage.

## Decisions

### Initialize in memory

Create the existing default character in `CharacterManager._ready()` without disk access, retaining its portrait and name for remaining classic code. Keep `start_rpg_character()` creating a new "Spieler" with the knife. Leave the start menu's in-memory heal in place but remove the reload. A null current character would break menu and shared world assumptions; retaining disk loading would contradict the requested removal.

### Remove the save API and its callers together

Remove saving from character setters, inventory and companion notifications, the manager and creation dialog while preserving all stat and inventory signals. Remove the SaveManager autoload and script after its callers are gone. The legacy dialog keeps its existing validation, portrait selection, wooden sword and return navigation, but no longer needs a unique save id; use an in-memory id compatible with the remaining classic code. Leaving no-op save methods would conceal stale dependencies.

### Preserve user data and unrelated state

Do not delete or migrate `user://characters/`; old files remain untouched but are ignored. Do not change the separate highscore manager or its files. No cross-run character restoration is provided; rolling back the code restores access to old files as they were, but does not restore changes made while this version ran.

## Risks / Trade-offs

- [Saved characters are no longer available] -> Explicitly document the breaking behavior and leave files unchanged.
- [Removing the save autoload exposes hidden callers or resource errors] -> Search scripts and scenes, run a clean headless import and targeted GUT tests.
- [Procedural startup or menu assumes a loaded character] -> Test startup, successful and failed generation, returning to the menu, and fresh repeated starts.
- [Accidental changes to user files during testing] -> Use isolated user data and sentinel files; preserve highscores and old character files.

## Migration Plan

1. Change initialization and all save callers as one runnable phase, then remove the unused autoload and script. Keep the dialog and classic scenes loadable.
2. Update affected GUT tests and run focused checks, followed by the existing suite in isolated user data. Check procedural-overworld overlap without implementing it.
3. Roll back the code change as a unit if necessary. No user-data migration or deletion is performed.
