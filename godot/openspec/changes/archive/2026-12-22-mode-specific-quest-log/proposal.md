# Proposal

## Why

The shared quest-log UI currently displays the seven classic-game quests in procedural runs, where they are irrelevant and can appear to progress from procedural dungeon clears. Each game mode needs objectives that reflect its own gameplay.

## What Changes

- Keep the existing seven quests for classic gameplay only.
- In procedural gameplay, show an objective to clear the current floor and show a boss-defeat objective only on floors containing a boss.
- Select quest content from the active game mode rather than inferring it from shared achievement progress.
- Out of scope: changing achievement rewards or the achievement catalogue, procedural floor generation, and quest persistence between runs.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `quests-achievements`: Define which quest objectives are shown in each game mode and how procedural objectives reflect the current floor and its boss.

## Impact

The quest model and quest-log UI will need mode-specific objective data. The active game mode must be available to the quest-log selection logic. Focused GUT coverage will verify that classic quests do not appear in procedural mode and that procedural boss objectives are conditional on the current floor.
