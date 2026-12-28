# Tasks

## 1. Remove companion support

- [x] 1.1 Remove the "Begleiter:" row and icon logic from the active character sheet and the "Wölfe" and "Allays" counts from the unused character widget, preserving their other fields and goods icons; run the affected UI tests. The additional UI test was omitted at the user's request.
- [x] 1.2 Remove companion state and wolf damage from `Character`, companion setup and pickup/pause hooks from `WorldLevel`, and the empty `Companions` nodes from both procedural world scenes. In the same runnable phase remove the companion folder, `companion_setup.gd` and their UID/import sidecars, companion-only sound bindings, the Allay-only test and companion-specific portions of shared tests. Preserve other stats, world interactions, pause behavior, shared sounds and assets; search live code and scenes for deleted classes, paths and UIDs, import the project and run affected character and procedural-world GUT tests.
- [x] 1.3 Validate the five specification deltas with `openspec validate remove-companions --strict`; verify the retirement metadata is present and the unrelated requirements are retained.
- [x] 1.4 Run `test_ING.bat` and verify the full suite, including both procedural worlds and character stats; confirm archived changes are untouched.
