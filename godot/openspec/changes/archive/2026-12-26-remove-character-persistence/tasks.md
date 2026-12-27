# Tasks

## 1. In-memory characters

- [x] 1.1 Replace startup/default and procedural character save/load with in-memory initialization; remove the menu reload while retaining healing. Update the unreachable creation dialog to create an in-memory character without unique save-file ids, retaining German validation text. Update its mixed GUT tests and start-menu tests; verify startup, menu healing, successful and failed procedural starts, and a fresh "Spieler" with knife on repeated starts.
- [x] 1.2 Remove character save calls from stat setters, inventory and companion changes while retaining their notifications. Remove the SaveManager autoload, script and save-only tests; update remaining callers/tests. Verify no SaveManager references remain and run focused character, inventory, companion, dialog and menu GUT tests using Arrange-Act-Assert with exactly one act statement.
- [x] 1.3 Add focused GUT regressions using isolated user data: an existing character-file sentinel remains unchanged and is not loaded; character creation and representative health, equipment and companion changes create or modify no character save files. Verify highscore persistence still works and run the affected tests.

## 2. Integration verification

- [x] 2.1 Run a clean headless Godot import and the existing GUT suite with isolated user data; verify the procedural world and remaining classic scenes load, existing German UI text is unchanged, and highscore files are not deleted.
- [x] 2.2 Smoke-test startup, procedural gameplay, returning to the menu and starting again; confirm the in-flight procedural-overworld plan still uses a single character within a run and has not been implemented or disrupted.

## Workflow follow-up

- Plan subsequent small changes to relocate shared character, item, enemy and other resource dependencies, then remove the requested classic folders and four classic scenes with their obsolete tests.
