extends GutTest

const QUEST_LOG_GUI_SCENE := preload("res://quests/quest_log_gui.tscn")
const PROCEDURAL_OVERWORLD_SCENE := preload("res://locations/procedural_overworld.tscn")


func after_each():
	if (
		get_tree().current_scene != null
		and get_tree().current_scene.scene_file_path == "res://locations/procedural_overworld.tscn"
	):
		get_tree().current_scene.queue_free()
		await get_tree().process_frame
	GameSession.reset()
	AchievementManager.reset()


func test_classic_quest_log_has_no_rows():
	# arrange
	GameSession.run_type = GameSession.RunType.CLASSIC
	var quest_log_gui: QuestLogGui = add_child_autofree(QUEST_LOG_GUI_SCENE.instantiate())

	# act
	quest_log_gui._show_menu()

	# assert
	assert_eq(0, quest_log_gui.quest_list.get_child_count())


func test_procedural_quest_log_renders_all_dungeon_objectives():
	# arrange
	_start_goblin_run()
	var normal_enemy: Enemy = autofree(Enemy.new())
	normal_enemy.stats = EnemyStats.new()
	var enemies: Array[Enemy] = [normal_enemy]
	var dungeon := DungeonFloor.new(
		null,
		Vector2i.ZERO,
		Vector2i.ONE,
		[],
		[],
		enemies,
		[]
	)
	var quest_log_gui: QuestLogGui = add_child_autofree(QUEST_LOG_GUI_SCENE.instantiate())

	# act
	quest_log_gui._show_menu(dungeon)

	# assert
	assert_eq(10, quest_log_gui.quest_list.get_child_count())
	assert_eq("Ebene 1 säubern", quest_log_gui.quest_list.get_child(0).get_node("TextBox/TitleLabel").text)
	assert_eq("Ebene 7 säubern", quest_log_gui.quest_list.get_child(6).get_node("TextBox/TitleLabel").text)


func test_overworld_quest_log_is_empty_before_entering_a_dungeon():
	# arrange
	var quest_log_gui: QuestLogGui = await _open_overworld(false)

	# act
	GameSession.display_state = GameSession.DisplayState.QUEST_LOG

	# assert
	assert_true(quest_log_gui.visible)
	assert_not_null(quest_log_gui.quest_log)
	assert_eq(quest_log_gui.quest_list.get_child_count(), 0)


func test_overworld_quest_log_is_empty_after_returning_from_a_dungeon():
	# arrange
	var quest_log_gui: QuestLogGui = await _open_overworld(true)

	# act
	GameSession.display_state = GameSession.DisplayState.QUEST_LOG

	# assert
	assert_true(quest_log_gui.visible)
	assert_not_null(quest_log_gui.quest_log)
	assert_eq(quest_log_gui.quest_list.get_child_count(), 0)


func test_long_quest_list_scrolls_from_first_to_last_row():
	# arrange
	_start_goblin_run()
	var dungeon_floor := DungeonFloor.new(null, Vector2i.ZERO, Vector2i.ONE, [], [], [], [])
	var quest_log_gui: QuestLogGui = add_child_autofree(QUEST_LOG_GUI_SCENE.instantiate())
	quest_log_gui._show_menu(dungeon_floor)
	await get_tree().process_frame
	await get_tree().process_frame
	var scroll := quest_log_gui.quest_list.get_parent() as ScrollContainer
	var first_row := quest_log_gui.quest_list.get_child(0) as Control
	var first_row_visible := first_row.global_position.y >= scroll.global_position.y

	# act
	scroll.ensure_control_visible(quest_log_gui.quest_list.get_child(9))

	# assert
	await get_tree().process_frame
	var scrollbar := scroll.get_v_scroll_bar()
	var last_row := quest_log_gui.quest_list.get_child(9) as Control
	assert_true(first_row_visible)
	assert_gt(scrollbar.max_value, scrollbar.page)
	assert_gt(scroll.scroll_vertical, 0)
	assert_lte(last_row.global_position.y + last_row.size.y, scroll.global_position.y + scroll.size.y + 1.0)


func _start_goblin_run() -> void:
	GameSession.start_procedural_run()
	GameSession.procedural_game_session.dungeon = GameSession.procedural_game_session.dungeons[0]
	AchievementManager.reset()
	GameSession._register_planned_bosses()


func _open_overworld(select_dungeon: bool) -> QuestLogGui:
	GameSession.start_procedural_run()
	if select_dungeon:
		GameSession.select_procedural_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)
	get_tree().change_scene_to_packed(PROCEDURAL_OVERWORLD_SCENE)
	await get_tree().process_frame
	var current_scene := get_tree().current_scene
	return current_scene.get_node("UI/QuestLogGui") as QuestLogGui
