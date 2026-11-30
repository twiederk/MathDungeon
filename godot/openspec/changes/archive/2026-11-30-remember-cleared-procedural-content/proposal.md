# Proposal

## Why

In the procedural dungeon, every visit to a level regenerates it from its stored seed. Enemies the player already defeated and items already picked up reappear whenever the player takes the stairs and comes back. This makes going back to an earlier level pointless and lets the player farm the same enemies and loot again.

## What Changes

- Remember, per procedural level, which generated enemies were defeated and which generated items were picked up.
- When a procedural level is generated again (stairs up or down), do not place the remembered enemies and items.
- Forget all remembered state when a new procedural run starts or the game session is reset.
- Enemies and items are identified by their position in the deterministic generation order of the level (same seed gives the same enemies and items in the same order), not by node path.

Out of scope:
- Items dropped by defeated enemies (loot is not part of the generated level and is not remembered).
- Saving this state to disk or across game restarts (it lives only as long as the current run).
- The classic (hand-built) worlds.
- Fixing how location clear bonuses count enemies across revisits (see design, risks).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `procedural-dungeon`: adds a requirement that defeated enemies and picked-up items of a level stay gone when the level is entered again within the same run.

## Impact

- `godot/classic/procedural_game_session.gd`: stores the cleared enemy and item indices per level and clears them on reset.
- `godot/classic/game_session.gd`: thin forwarding functions, as for the other procedural state.
- `godot/procedural/proc_gen_world.gd`: skips remembered enemies and items when placing and records new defeats and pick-ups.
- `godot/test/`: GUT tests for the stored state and the placement filtering.
- Approach is modelled on `LevelStats.gd` / `Map.gd` of the DungeonCrawler project, adapted because generated nodes have no stable node path.
