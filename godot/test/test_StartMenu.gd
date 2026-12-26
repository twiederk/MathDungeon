extends GutTest

const START_MENU_SCENE = preload("res://gui/start_menu.tscn")


class FailingProceduralSession:
	extends ProceduralGameSession

	func start_procedural_run() -> FloorConfig:
		return null


var original_character: Character
var original_procedural_session: ProceduralGameSession
var created_save_path := ""


func before_each():
	original_character = CharacterManager.current
	original_procedural_session = GameSession.procedural_game_session


func after_each():
	CharacterManager.current = original_character
	GameSession.procedural_game_session = original_procedural_session
	GameSession.difficulty_level = GameSession.DifficultyLevel.NORMAL
	GameSession.game_mode = GameSession.GameMode.NORMAL
	GameSession.reset()
	AchievementManager.reset()
	if not created_save_path.is_empty() and FileAccess.file_exists(created_save_path):
		DirAccess.remove_absolute(created_save_path)
	created_save_path = ""


func test_menu_shows_only_procedural_start_highscores_and_quit():
	# arrange
	var menu: StartMenu = START_MENU_SCENE.instantiate()

	# act
	add_child_autofree(menu)

	# assert
	var container: VBoxContainer = menu.get_node("CenterContainer/VBoxContainer")
	var button_labels: Array[String] = []
	for child in container.get_children():
		if child is Button:
			button_labels.append(child.text)
	assert_eq(button_labels, ["Generisches Spiel starten", "Bestenliste", "Beenden"])
	assert_eq(menu.get_viewport().gui_get_focus_owner(), menu.start_button)
	assert_null(menu.get_node_or_null("CharacterWidget"))


func test_opening_menu_reloads_and_heals_current_character():
	# arrange
	var character := Character.new()
	character.id = "test_start_menu_%s" % Time.get_ticks_usec()
	character.display_name = "Saved name"
	character.portrait_id = "000"
	var path := "user://characters/%s.save" % character.id
	assert_false(FileAccess.file_exists(path))
	if FileAccess.file_exists(path):
		return
	SaveManager.save_character(character)
	created_save_path = path
	character.display_name = "Unsaved name"
	character.hit_points = 0
	CharacterManager.current = character
	var menu: StartMenu = START_MENU_SCENE.instantiate()

	# act
	add_child_autofree(menu)

	# assert
	assert_eq(CharacterManager.current.display_name, "Saved name")
	assert_eq(CharacterManager.current.hit_points, CharacterManager.current.max_hit_points)


func test_procedural_start_resets_settings_and_opens_world():
	# arrange
	var menu: StartMenu = add_child_autofree(START_MENU_SCENE.instantiate())
	GameSession.difficulty_level = GameSession.DifficultyLevel.HARD
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.score = 123
	AchievementManager.unlocked_achievements.append("dungeon")

	# act
	menu._on_start_generic_button_pressed()

	# assert
	assert_eq(GameSession.difficulty_level, GameSession.DifficultyLevel.NORMAL)
	assert_eq(GameSession.game_mode, GameSession.GameMode.NORMAL)
	assert_eq(GameSession.score, 0)
	assert_true(AchievementManager.unlocked_achievements.is_empty())
	assert_false(GameSession.run_active)
	assert_eq(CharacterManager.current.id, CharacterManager.RPG_CHARACTER_ID)
	assert_eq(CharacterManager.current.inventory.get_weapon_id(), "rpg_weapon_knife")
	await wait_process_frames(2)
	assert_not_null(get_tree().current_scene)
	if get_tree().current_scene != null:
		assert_eq(get_tree().current_scene.scene_file_path, "res://procedural/proc_gen_world.tscn")
		get_tree().current_scene.queue_free()
		await wait_process_frames(1)


func test_failed_generation_keeps_menu_and_current_character():
	# arrange
	var menu: StartMenu = add_child_autofree(START_MENU_SCENE.instantiate())
	GameSession.procedural_game_session = FailingProceduralSession.new()
	GameSession.difficulty_level = GameSession.DifficultyLevel.HARD
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	var current_character := CharacterManager.current

	# act
	menu._on_start_generic_button_pressed()

	# assert
	assert_eq(GameSession.difficulty_level, GameSession.DifficultyLevel.NORMAL)
	assert_eq(GameSession.game_mode, GameSession.GameMode.NORMAL)
	assert_false(GameSession.run_active)
	assert_same(CharacterManager.current, current_character)
	assert_true(is_instance_valid(menu))
	assert_null(get_tree().current_scene)
