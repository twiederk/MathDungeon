# Tasks

## 1. Remove portraits

- [x] 1.1 Remove portrait fields, catalog preload and manager assignments; remove the portrait node and code from the character widget while retaining its other fields. Delete the portrait scripts, catalog, image folder and corresponding UID/import sidecars as one runnable change; verify no live code or resource references to the deleted portrait paths, classes, IDs or UIDs remain.
- [x] 1.2 Delete the portrait-catalog GUT test and its UID sidecar; remove only portrait-specific setup and assertions from the character, manager and start-menu tests. Add a focused GUT test that refreshes the retained widget without a portrait and checks its remaining character details, following Arrange-Act-Assert with a single act statement; run the affected tests.
- [x] 1.3 Update the current `character-inventory` spec's purpose to remove the obsolete portrait reference; check that the delta removes the portrait requirement and retains the other display behavior.
- [x] 1.4 Run `test.bat` and verify character initialization, start-menu behavior, and the remaining game tests pass; confirm archived change records remain untouched.
