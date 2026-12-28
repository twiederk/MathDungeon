# Proposal

## Why

The `res://procedural` folder contains shared world resources as well as procedural dungeon resources. Renaming it to `res://world` better reflects its contents.

## What Changes

- Rename `res://procedural` to `res://world`, keeping all contained filenames, structure, and resources.
- Update active references, project settings, tests, and directly affected documentation to the new paths.
- Preserve resource identities, game behavior, user data, and existing procedural names that are not folder paths.

Out of scope: gameplay changes, moving individual resources elsewhere, renaming scripts or classes, restoring prior loot definitions, and rewriting archived change records.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This is a path-only refactor; existing behavior specifications remain unchanged.

## Impact

The renamed folder contains world scenes, scripts, textures, tilesets, import metadata, and UID sidecars. Project autoloads, scene transitions, scene and resource dependencies, and GUT tests reference its current path. No dependencies are added.
