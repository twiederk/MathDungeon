# Proposal

## Why

Animated enemies currently begin at the same point in their idle animation, making groups appear synchronized. Randomizing each animated enemy's initial frame will make their motion feel less repetitive.

## What Changes

- Start animated enemy instances at a randomized frame when they enter the scene.
- Apply the behavior to any enemy using an animated sprite, including procedural enemies; static sprites remain unchanged.
- Out of scope: guaranteeing unique frames among active enemies, changing animation playback or timing, and changing non-enemy animations.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `enemies-combat`: Specify randomized starting frames for animated enemy instances.

## Impact

- Affects shared enemy initialization in `enemies/enemy.gd`, currently animated procedural enemy scenes, and focused GUT coverage.
- No new dependencies or public APIs.
