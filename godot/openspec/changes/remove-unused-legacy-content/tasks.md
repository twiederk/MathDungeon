# Tasks

## 1. Retire character creation

- [ ] 1.1 Remove the character-creation dialog and portrait-button scripts/scenes, their image and import metadata, and the wooden-sword resource/art chain (`gui/character_create_dialog.*`, `gui/character_create_image.png` and its import file, `gui/portrait_button.*`, `items/sword_wood.tres`, `items/sword_wood_atlas_texture.tres`, and `items/items.png` with its import file). Remove `test/test_character_create_dialog.gd` and its UID sidecar, plus the creation-only test and helper in `test/test_CharacterManager.gd`; verify no references to the removed classes or paths remain.
- [ ] 1.2 Run `test.bat` and verify the remaining character-manager, portrait-catalogue, and procedural tests pass.

## 2. Remove disconnected classic content

- [ ] 2.1 Remove `classic/classic_player.gd` and its UID, `classic/player.tscn`, `classic/classic_world.gd` and its UID, `classic/nether.gd` and its UID, and `classic/dungeon_title.gd`/`.tscn` with script UID; preserve shared components listed in design.md and verify no references to removed paths or UIDs remain.
- [ ] 2.2 Remove `classic/world_tiles.tres`, `classic/world_tiles.png` and its import file, and `classic/lava.png` and its import file. Remove the unused badge images `quests/badges/conquere_nether_fortress.png`, `conquere_woodland_mansion.png`, `enderdragon.png`, `eyes_of_ender.png`, `lighter.png`, and `nether.png`, including their import files; verify no remaining project references point to these assets.
- [ ] 2.3 Run a headless Godot editor import and `test.bat`; verify the project loads with the procedural start flow and all GUT tests pass.
