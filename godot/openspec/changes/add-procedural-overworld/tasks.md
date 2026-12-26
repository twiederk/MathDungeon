# Tasks

## 1. Dungeon-specific quest and boss state

- [x] 1.1 Assign stable identities to the two dungeon plans and scope planned boss registration, linking, and rewards to dungeon plus floor; add focused GUT tests for both floor-3 bosses, independent rewards, and revisits.
- [x] 1.2 Filter floor and boss quests to the active dungeon without resetting progress; add GUT tests for switching and restoring each dungeon's quests, and verify classic gameplay continues to create no quests.
- [x] 1.3 Run the affected GUT tests and verify the existing procedural start, dungeon navigation, and run ending remain playable before changing the route.

## 2. Fixed overworld and transitions

- [x] 2.1 Create reusable `locations/dungeon_entrance.tscn` using `res://locations/dungeon_entrance.png` as its sprite, and a hand-built procedural overworld with two reachable, fixed entrances and distinguishable German player-visible labels; verify both identities and their positions with focused GUT tests.
- [x] 2.2 Route procedural startup to the overworld, select the matching existing dungeon on entry, and return from first-floor up stairs to that entrance with ignore-until-exit protection; add GUT tests for both entrances, invalid identity, return, re-entry, and unchanged intermediate stairs.
- [x] 2.3 Make the overworld quest log open without dungeon quests or errors and retain the existing player UI, pause-menu ending, and timed-run expiry; test the empty log, pause exit, and timer behavior with focused GUT cases.
- [x] 2.4 Add GUT coverage for a complete goblin-to-overworld-to-slime-to-goblin round trip, asserting independent floor seeds, enemy/item progress, boss quests, character state, score, and timer; use Arrange-Act-Assert with a single statement in each act section.
- [ ] 2.5 Run the affected GUT tests and manually verify both labeled entrances, movement, return spawn, and pause-menu ending in normal and timed procedural runs.
