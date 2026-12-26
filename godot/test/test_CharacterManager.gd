extends GutTest


const CHARACTER_MANAGER_SCRIPT := preload("res://characters/character_manager.gd")
const CHARACTER_SENTINEL_PATH := "user://characters/000.save"
const CHARACTER_SENTINEL := '{"id":"000","display_name":"Old saved character","portrait_id":"000","hit_points":2}'

var sentinel_created := false


func after_each():
	if sentinel_created and FileAccess.file_exists(CHARACTER_SENTINEL_PATH):
		if FileAccess.get_file_as_string(CHARACTER_SENTINEL_PATH) == CHARACTER_SENTINEL:
			DirAccess.remove_absolute(CHARACTER_SENTINEL_PATH)
	sentinel_created = false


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


func test_default_character_ignores_existing_save():
	# arrange
	if not _create_isolated_sentinel():
		return
	var manager := CHARACTER_MANAGER_SCRIPT.new()

	# act
	add_child_autofree(manager)

	# assert
	assert_eq(manager.current.display_name, "Steve")
	assert_eq(manager.current.hit_points, manager.current.max_hit_points)
	assert_eq(FileAccess.get_file_as_string(CHARACTER_SENTINEL_PATH), CHARACTER_SENTINEL)


func _create_isolated_sentinel() -> bool:
	var isolated_user_dir := OS.get_environment("MATHDUNGEON_TEST_USER_DIR")
	var user_dir := ProjectSettings.globalize_path("user://").replace("\\", "/").simplify_path()
	if isolated_user_dir.is_empty() or isolated_user_dir.replace("\\", "/").simplify_path() != user_dir:
		pending("Set MATHDUNGEON_TEST_USER_DIR to the isolated user-data directory")
		return false
	var error := DirAccess.make_dir_recursive_absolute("user://characters")
	assert_eq(error, OK)
	if error != OK:
		return false
	assert_false(FileAccess.file_exists(CHARACTER_SENTINEL_PATH), "Refusing to overwrite an existing character file")
	if FileAccess.file_exists(CHARACTER_SENTINEL_PATH):
		return false
	var file := FileAccess.open(CHARACTER_SENTINEL_PATH, FileAccess.WRITE)
	assert_not_null(file)
	if file == null:
		return false
	file.store_string(CHARACTER_SENTINEL)
	file.close()
	sentinel_created = true
	return true
