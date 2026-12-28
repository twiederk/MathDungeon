# Design

## Context

The folder contains 58 files, including scene and texture imports and script UID sidecars. Project autoloads, scene files, scripts, and tests refer to its paths. The current main specs contain no `res://procedural/` paths. See the proposal for scope.

## Goals / Non-Goals

**Goals:**
- Keep the game runnable after the coordinated relocation and preserve resource identity.
- Catch stale paths and broken resource loading, including runtime scene transitions and autoloads.

**Non-Goals:**
- Change game behavior or identifiers that merely contain the word `procedural`.
- Rewrite historical OpenSpec archives or manipulate user data.

## Decisions

1. Move the entire folder as a unit and retain its filenames, `.uid` sidecars, and `.import` files. Update path-bearing metadata as needed rather than regenerate identities deliberately. This is less error-prone than selectively moving resources or recreating them.
2. Update active references from `res://procedural/` to `res://world/`, including autoload settings, resource and scene dependencies, transition paths, tests, and directly affected documentation. Inspect other folder-path forms as well. Do not blanket-replace identifiers, labels, or historical archives.
3. Perform the move and reference updates together as one runnable phase. Reimport using Godot and validate both scene/resource loading and existing GUT tests after the coordinated change. A staged change that removes the old folder before updating references would temporarily break startup.

## Risks / Trade-offs

- Stale paths or import metadata can break startup or fail only during scene transitions -> search active files, reimport, and verify autoloads, world scenes, and referenced resources load.
- Resource identities or serialized behavior can change unintentionally -> retain UID sidecars and import metadata and inspect relocation differences for changes beyond paths.
- Existing gameplay defects could be mistaken for relocation regressions -> compare against the pre-change baseline; do not silently restore or modify unrelated data.

## Migration Plan

Move the folder and update active references together, then reimport and run validation. If rollback is needed, reverse this change as a unit without touching user data or unrelated work.
