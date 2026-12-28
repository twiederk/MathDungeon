# Proposal

## Why

Item resources are split between `res://items` and `res://procedural/items`, making related assets and code harder to find. Consolidating them puts item content in one location.

## What Changes

- Move all content of `res://procedural/items` into `res://items` and remove the empty source directory.
- Update active resource paths, tests and item documentation, preserving Godot resource identity and existing gameplay.
- Keep all existing `res://items` content.

Out of scope: gameplay changes, item balancing, renaming or reorganizing other assets, and rewriting archived change records.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This is a behavior-preserving relocation.

## Impact

Affected files include item scripts, scenes, resources, artwork and metadata; enemy loot definitions; procedural generation; character setup; tests; and item documentation. No dependencies are added.
