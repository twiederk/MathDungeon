# Design

## Context

`Overworld` classifies terrain in a stable order, selects a grass start with the world seed, and currently selects the first closest terrain cell by Manhattan distance. It derives that same start on dungeon return, then places the returning player at the matching entrance. Existing tests assert the unrestricted nearest-cell rule and first-cell tie behavior.

## Goals / Non-Goals

**Goals:** Apply both distance constraints to each existing terrain-specific entrance and retain reproducible placement and return handling.

**Non-Goals:** Guarantee terrain availability or reachability, change player spawn selection, or change entrance collision behavior.

## Decisions

1. Use a named five-tile threshold and the existing Manhattan calculation. Before placing an entrance, filter out required-terrain cells less than five tiles from the initial start or any already placed entrance, then choose the remaining cell nearest the start; five is inclusive. Keeping the current metric avoids changing how distance is ranked. Euclidean or diagonal-step distances were considered but would produce different placements.
2. Keep the first minimum in the existing cell order to preserve deterministic ties. Search relative to the seed-selected initial start even on a return, rather than the returning player's current position.
3. Keep the existing goblin-then-slime order. Each later entrance considers the earlier placements; do not backtrack to find an alternative pair. If no eligible cell exists, do not instantiate that entrance, but continue to consider later dungeons. Report the no-eligible-cell condition through a diagnostic rather than silently falling back to an invalid position. Do not retry the seed or change terrain. The existing missing-active-entrance error and start-menu return remain in place on dungeon return.
4. Update the existing nearest-placement and tie tests, and add focused boundary, inter-entrance separation, no-eligible-cell and dungeon-return coverage. Use actual tile coordinates in assertions so the tests distinguish Manhattan distance from other metrics.

## Risks / Trade-offs

- [Some seeds lose a dungeon even though a different first entrance could allow both] -> Preserve the existing placement order and nearest eligible selection; never relax the minimum or backtrack to preserve availability.
- [Recreating a world with changed placement rules may not find an entrance for an already active dungeon] -> Retain the existing explicit error and start-menu return instead of placing the player incorrectly.
- [Entrance trigger geometry could change independently of tile distance] -> Keep existing signal and arrival-guard semantics; verify the current geometry through the round-trip test.

## Migration Plan

Implement placement and the corresponding test updates together in a runnable phase, then run the targeted GUT tests. No data migration is planned; reverting the code restores the previous placement rule.
