extends GutTest


const CHARACTER_MANAGER_SCRIPT := preload("res://characters/character_manager.gd")


func test_manager_initializes_default_character():
	# arrange
	var manager := CHARACTER_MANAGER_SCRIPT.new()

	# act
	add_child_autofree(manager)

	# assert
	assert_not_null(manager.current)
	assert_eq(manager.current.id, "000")
	assert_eq(manager.current.display_name, "Steve")
	assert_eq(manager.current.portrait_id, "000")


func test_new_rpg_character_uses_procedural_name():
	# act
	var character: Character = CharacterManager._create_rpg_character()

	# assert
	assert_eq(character.display_name, "Spieler")


func test_start_rpg_character_replaces_previous_character_with_fresh_knife():
	# arrange
	var original := CharacterManager.current
	CharacterManager.start_rpg_character()
	var previous := CharacterManager.current
	previous.hit_points = 1
	previous.base_damage = 9

	# act
	CharacterManager.start_rpg_character()

	# assert
	assert_ne(CharacterManager.current, previous)
	assert_eq(CharacterManager.current.display_name, "Spieler")
	assert_eq(CharacterManager.current.hit_points, CharacterManager.current.max_hit_points)
	assert_eq(CharacterManager.current.base_damage, 0)
	assert_eq(CharacterManager.current.inventory.get_weapon_id(), "rpg_weapon_knife")
	CharacterManager.current = original
