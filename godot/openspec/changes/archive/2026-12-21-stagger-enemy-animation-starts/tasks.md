# Tasks

## 1. Enemy Animation Initialization

- [x] 1.1 Randomize the active frame for enemy `AnimatedSprite2D` nodes with a non-empty active animation in the shared enemy initialization path; add a GUT test using a fixed RNG seed and verify the selected frame matches the derived expected frame and playback remains active.
- [x] 1.2 Add a GUT regression test confirming a static enemy sprite retains its configured frame, then run `godot/test.bat` and confirm the enemy tests and existing suite pass.
