# Design

## Context

Enemy scenes share `enemies/enemy.gd`. Its ready handler initializes health and sprite mirroring; regular enemy scenes currently use `Sprite2D`, while procedural enemy scenes include `AnimatedSprite2D` with autoplay. See proposal.md for motivation and the spec delta for required behavior.

## Goals / Non-Goals

**Goals:**
- Apply a random initial frame only when the enemy sprite is animated and its active animation has frames.
- Keep the selected animation playing and preserve existing health and flip initialization.
- Cover animated and static sprite behavior with focused GUT tests.

**Non-Goals:**
- Guarantee unique starting frames across enemies or alter animation speed, frame order, or playback mode.

## Decisions

- Select the frame in the shared enemy ready initialization path, using the active animation's frame count and Godot's random-number generator. This covers any current or future enemy scene with an animated sprite without duplicating setup in individual scene files.
- Leave `Sprite2D` setup unchanged. Resetting animation playback or adding per-scene offsets would add complexity without improving the requested phase variation.
- Test that animated instances begin on the frame derived from a fixed RNG seed, remain animated, and that static enemy frame settings are unaffected. Do not assert uniqueness or hard-code a random value.

## Risks / Trade-offs

- Random selection can produce matching frames for different enemies, especially for animations with few frames; uniqueness is explicitly not required.
- A sprite with no frames in its active animation cannot be assigned a valid random frame; initialization should avoid selecting a frame in that case.

## Migration Plan

No migration is required. Existing enemy scenes continue using their current sprite resources and animation definitions.
