# Tasks

## 1. Remove knife from procedural room loot

- [x] 1.1 Remove the knife scene from `ItemGenerator`'s random item pool and update the parameterized pool expectations in `test/test_DungeonGenerator.gd` so no tier at any tested level includes `weapon_knife`, while other eligible items remain unchanged. Verify all `test_item_pools_follow_level_and_room_tier` cases pass.
