extends GutTest


func after_each():
	GameSession.difficulty_level = GameSession.DifficultyLevel.NORMAL
	GameSession.display_state = GameSession.DisplayState.NONE
	GameSession.world_seed = GameSession.NO_SEED
	GameSession.game_mode = GameSession.GameMode.NORMAL
	GameSession.run_type = GameSession.RunType.CLASSIC
	GameSession.run_duration_seconds = GameSession.RUN_DURATION_SECONDS
	GameSession.run_active = false
	GameSession.run_time_left = 0.0
	GameSession.procedural_game_session.reset_procedural_progression()


func test_reset():
	# act
	GameSession.reset()
	
	# assert
	assert_eq(0, GameSession.score)


func test_reset_restores_classic_run_type():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL

	# act
	GameSession.reset()

	# assert
	assert_eq(GameSession.run_type, GameSession.RunType.CLASSIC)


func test_start_classic_run_sets_classic_run_type():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL

	# act
	GameSession.start_classic_run()

	# assert
	assert_eq(GameSession.run_type, GameSession.RunType.CLASSIC)


func test_toggle_difficulty_level():
	# arrange
	GameSession.difficulty_level = GameSession.DifficultyLevel.HARD
	
	# act
	GameSession.toggle_difficulty_level()
	
	# assert
	assert_eq(GameSession.difficulty_level, GameSession.DifficultyLevel.NORMAL)


func test_reset_keeps_difficulty_level():
	# arrange
	GameSession.difficulty_level = GameSession.DifficultyLevel.HARD
	
	# act
	GameSession.reset()
	
	# assert
	assert_eq(GameSession.difficulty_level, GameSession.DifficultyLevel.HARD)


func test_reset_clears_the_world_seed():
	# arrange
	GameSession.world_seed = 4711
	
	# act
	GameSession.reset()
	
	# assert
	assert_eq(GameSession.world_seed, GameSession.NO_SEED)


func test_get_or_create_world_seed_creates_a_seed():
	# arrange
	GameSession.world_seed = GameSession.NO_SEED
	
	# act
	var world_seed = GameSession.get_or_create_world_seed()
	
	# assert
	assert_ne(world_seed, GameSession.NO_SEED)


func test_get_or_create_world_seed_returns_the_same_seed_twice():
	# arrange
	GameSession.world_seed = GameSession.NO_SEED
	var first_seed = GameSession.get_or_create_world_seed()
	
	# act
	var second_seed = GameSession.get_or_create_world_seed()
	
	# assert
	assert_eq(second_seed, first_seed)


func test_get_or_create_world_seed_keeps_an_existing_seed():
	# arrange
	GameSession.world_seed = 4711
	
	# act
	var world_seed = GameSession.get_or_create_world_seed()
	
	# assert
	assert_eq(world_seed, 4711)


func test_start_procedural_run_creates_both_plans_without_selecting_a_dungeon():
	# arrange
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(ProceduralGameSession.SLIME_DUNGEON_ID)
	GameSession.procedural_game_session.procedural_level = 3

	# act
	var started := GameSession.start_procedural_run()

	# assert
	assert_true(started)
	assert_eq(GameSession.procedural_game_session.procedural_level, ProceduralGameSession.FIRST_PROCEDURAL_LEVEL)
	assert_eq(GameSession.procedural_game_session.dungeons.size(), 2)
	assert_eq(GameSession.procedural_game_session.dungeons[0].dungeon_id, ProceduralGameSession.GOBLIN_DUNGEON_ID)
	assert_eq(GameSession.procedural_game_session.dungeons[1].dungeon_id, ProceduralGameSession.SLIME_DUNGEON_ID)
	assert_null(GameSession.procedural_game_session.dungeon)
	assert_eq(GameSession.run_type, GameSession.RunType.PROCEDURAL)


func test_start_procedural_run_clears_generated_boss_achievements():
	# arrange
	var boss := _create_boss()
	AchievementManager.register_planned_boss(
		ProceduralGameSession.GOBLIN_DUNGEON_ID,
		3,
		boss.stats
	)
	AchievementManager.link_generated_boss(ProceduralGameSession.GOBLIN_DUNGEON_ID, 3, boss)
	AchievementManager.track_enemy_defeat(boss)

	# act
	GameSession.start_procedural_run()

	# assert
	assert_eq(4, AchievementManager.generated_boss_quests.size())
	assert_eq(AchievementManager.ACHIEVEMENTS["generated_boss_goblin_3"].bonus, 700)
	assert_eq(AchievementManager.ACHIEVEMENTS["generated_boss_slime_3"].bonus, 700)
	assert_true(AchievementManager.unlocked_achievements.is_empty())


func test_procedural_run_registers_all_planned_boss_quests():
	# arrange

	# act
	GameSession.start_procedural_run()

	# assert
	var boss_ids: Array[String] = []
	for quest in AchievementManager.generated_boss_quests:
		boss_ids.append(quest.achievement_id)
	var expected_ids := [
		"generated_boss_goblin_3",
		"generated_boss_goblin_5",
		"generated_boss_goblin_7",
		"generated_boss_slime_3"
	]
	for achievement_id in expected_ids:
		var floor_index := 3 if achievement_id.ends_with("_3") else int(achievement_id.get_slice("_", 3))
		assert_eq(AchievementManager.ACHIEVEMENTS[achievement_id].bonus, 400 + 100 * floor_index)
	assert_eq(expected_ids, boss_ids)


func test_started_run_uses_the_planned_floor_configs():
	# arrange
	_start_goblin_run()
	var dungeon := GameSession.procedural_game_session.dungeon
	var planned := dungeon.get_floor_config(2)

	# act
	var requested := GameSession.get_procedural_floor_config(2)

	# assert
	assert_eq(requested.seed_value, planned.seed_value)
	assert_eq(requested.level, 2)


func test_started_run_does_not_expose_its_stored_config():
	# arrange
	_start_goblin_run()
	var first := GameSession.get_procedural_floor_config(1)
	var original_seed := first.seed_value
	first.seed_value = 0
	first.size = Vector2i.ZERO

	# act
	var second := GameSession.get_procedural_floor_config(1)

	# assert
	assert_eq(second.seed_value, original_seed)
	assert_eq(second.size, Vector2i(39, 22))


func test_started_run_rejects_an_invalid_floor_index(index = use_parameters([0, -1, 8, 41])):
	# arrange
	_start_goblin_run()

	# act
	var config := GameSession.get_procedural_floor_config(index)

	# assert
	assert_null(config)
	assert_push_error("Dungeon floor index is outside the dungeon plan.")


func test_new_procedural_run_replaces_the_dungeon_plan():
	# arrange
	_start_goblin_run()
	var previous := GameSession.procedural_game_session.dungeon
	var previous_plans := GameSession.procedural_game_session.dungeons.duplicate()
	GameSession.mark_procedural_enemy_cleared(1, 2)

	# act
	GameSession.start_procedural_run()

	# assert
	assert_null(GameSession.procedural_game_session.dungeon)
	assert_eq(GameSession.procedural_game_session.dungeons.size(), 2)
	assert_ne(GameSession.procedural_game_session.dungeons[0], previous_plans[0])
	assert_ne(GameSession.procedural_game_session.dungeons[1], previous_plans[1])
	assert_false(GameSession.procedural_game_session.dungeons[0].is_enemy_cleared(1, 2))


func test_procedural_level_configuration_is_stable_when_requested_again():
	# arrange
	_start_goblin_run()
	var first_config = GameSession.procedural_game_session.get_procedural_floor_config(2)

	# act
	var second_config = GameSession.procedural_game_session.get_procedural_floor_config(2)

	# assert
	assert_eq(second_config.seed_value, first_config.seed_value)
	assert_eq(second_config.size, first_config.size)
	assert_eq(second_config.splits, first_config.splits)
	assert_eq(second_config.level, 2)
	assert_ne(second_config, first_config)


func test_returned_procedural_level_configuration_does_not_change_the_dungeon_configuration():
	# arrange
	_start_goblin_run()
	var first_config = GameSession.procedural_game_session.get_procedural_floor_config(1)
	var original_seed = first_config.seed_value
	first_config.seed_value = GameSession.NO_SEED
	first_config.size = Vector2i.ONE
	first_config.splits = 0
	first_config.level = 99

	# act
	var second_config = GameSession.procedural_game_session.get_procedural_floor_config(1)

	# assert
	assert_eq(second_config.seed_value, original_seed)
	assert_eq(second_config.size, ProceduralGameSession.FIRST_PROCEDURAL_LEVEL_SIZE)
	assert_eq(second_config.splits, ProceduralGameSession.FIRST_PROCEDURAL_LEVEL_SPLITS)
	assert_eq(second_config.level, 1)


func test_procedural_level_configuration_stores_requested_level_index(parameters = use_parameters([
	[1],
	[2],
	[3],
	[4],
	[5],
	[6],
	[7],
])):
	# arrange
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)
	var level_index = parameters[0]

	# act
	var level_config = GameSession.get_procedural_floor_config(level_index)

	# assert
	assert_eq(level_config.level, level_index)


func test_run_creates_both_plans_and_selects_one(selection = use_parameters([0, 1])):
	# arrange
	var session := ProceduralGameSession.new()
	session.start_procedural_run()
	session.procedural_level = 3
	session.procedural_spawn_at_end = true
	var selected_plan: Dungeon = session.dungeons[selection]

	# act
	var selected := session.select_dungeon(selected_plan.dungeon_id)

	# assert
	assert_true(selected)
	assert_eq(session.dungeon, selected_plan)
	assert_eq(session.procedural_level, ProceduralGameSession.FIRST_PROCEDURAL_LEVEL)
	assert_false(session.procedural_spawn_at_end)


func test_start_creates_both_dungeon_plans_without_selecting_one():
	# arrange
	var session := ProceduralGameSession.new()
	var root_children := get_tree().root.get_child_count()

	# act
	var started := session.start_procedural_run()

	# assert
	assert_true(started)
	assert_eq(session.dungeons.size(), 2)
	assert_eq(session.dungeons[0].get_floor_count(), 7)
	assert_eq(session.dungeons[1].get_floor_count(), 3)
	assert_eq(session.dungeons[0].dungeon_id, ProceduralGameSession.GOBLIN_DUNGEON_ID)
	assert_eq(session.dungeons[1].dungeon_id, ProceduralGameSession.SLIME_DUNGEON_ID)
	assert_null(session.dungeon)
	assert_eq(get_tree().root.get_child_count(), root_children)
	for plan in session.dungeons:
		for floor_index in range(1, plan.get_floor_count() + 1):
			var config := plan.get_floor_config(floor_index)
			assert_eq(config.level, floor_index)
			assert_ne(config.seed_value, 0)
			assert_eq(plan.get_floor_enemy_count(floor_index), Dungeon.UNKNOWN_FLOOR_ENEMY_COUNT)


func test_invalid_dungeon_identity_does_not_change_the_active_plan():
	# arrange
	var session := ProceduralGameSession.new()
	session.start_procedural_run()
	session.select_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)
	var active_dungeon := session.dungeon

	# act
	var selected := session.select_dungeon("unknown")

	# assert
	assert_false(selected)
	assert_same(session.dungeon, active_dungeon)
	assert_push_error("Unknown procedural dungeon identity: unknown.")


func test_floor_config_without_an_active_dungeon_reports_an_error():
	# arrange
	var session := ProceduralGameSession.new()
	session.start_procedural_run()

	# act
	var config := session.get_procedural_floor_config(1)

	# assert
	assert_null(config)
	assert_push_error("No procedural dungeon is active.")


func test_reset_discards_both_dungeon_plans():
	# arrange
	var session := ProceduralGameSession.new()
	session.start_procedural_run()
	session.procedural_level = 2
	session.procedural_spawn_at_end = true

	# act
	session.reset_procedural_progression()

	# assert
	assert_true(session.dungeons.is_empty())
	assert_null(session.dungeon)
	assert_eq(session.procedural_level, ProceduralGameSession.FIRST_PROCEDURAL_LEVEL)
	assert_false(session.procedural_spawn_at_end)


func test_selected_dungeon_keeps_its_progress_and_quests_across_stairs(selection = use_parameters([0, 1])):
	# arrange
	var original_session := GameSession.procedural_game_session
	var session := ProceduralGameSession.new()
	GameSession.procedural_game_session = session
	GameSession.start_procedural_run()
	session.select_dungeon(session.dungeons[selection].dungeon_id)
	var selected := session.dungeon
	var inactive := session.dungeons[1 - selection]
	var floor_seed := selected.get_floor_config(1).seed_value
	selected.record_floor_enemy_count(1, 2)
	GameSession.mark_procedural_enemy_cleared(1, 0)
	GameSession.mark_procedural_item_picked_up(1, 1)
	var quest_log := QuestLog.new()
	var world: ProcGenWorld = autofree(ProcGenWorld.new())

	# act
	var levels := _round_trip_dungeon(world)

	# assert
	assert_eq(levels, [2, 1])
	assert_eq(session.dungeon, selected)
	assert_eq(GameSession.get_procedural_floor_config(1).seed_value, floor_seed)
	assert_true(GameSession.is_procedural_enemy_cleared(1, 0))
	assert_true(GameSession.is_procedural_item_picked_up(1, 1))
	assert_false(inactive.is_enemy_cleared(1, 0))
	assert_false(inactive.is_item_picked_up(1, 1))
	assert_eq(inactive.get_floor_enemy_count(1), Dungeon.UNKNOWN_FLOOR_ENEMY_COUNT)
	assert_eq(quest_log.quests.size(), selected.get_floor_count())
	assert_eq(quest_log.get_progress(quest_log.quests[0]), Vector2i(1, 2))
	var expected_floors := [3, 5, 7] if selection == 0 else [3]
	var boss_quests: Array[Quest] = []
	for quest in quest_log.get_quests():
		if quest.achievement_id.begins_with("generated_boss_"):
			boss_quests.append(quest)
	assert_eq(boss_quests.size(), expected_floors.size())
	for index in expected_floors.size():
		var floor_index: int = expected_floors[index]
		var stats := selected.get_boss_stats(floor_index)
		var quest := boss_quests[index]
		assert_eq(quest.achievement_id, "generated_boss_%s_%d" % [selected.dungeon_id, floor_index])
		assert_eq(quest.title, "Besiege %s" % stats.name)
		assert_eq(AchievementManager.ACHIEVEMENTS[quest.achievement_id].title, "%s besiegt!" % stats.name)
	GameSession.procedural_game_session = original_session


func _round_trip_dungeon(world: ProcGenWorld) -> Array[int]:
	world._handle_stair_transition(true)
	var descended := GameSession.get_procedural_level()
	world._handle_stair_transition(false)
	return [descended, GameSession.get_procedural_level()]


func test_procedural_level_progression(parameters = use_parameters([
	[1, Vector2i(39, 22), 3],
	[2, Vector2i(39, 22), 3],
	[3, Vector2i(44, 27), 3],
	[4, Vector2i(44, 27), 3],
	[5, Vector2i(49, 32), 4],
	[6, Vector2i(49, 32), 4],
	[7, Vector2i(54, 37), 4],
	[8, Vector2i(54, 37), 4],
	[9, Vector2i(59, 42), 4],
	[10, Vector2i(59, 42), 4],
	[23, Vector2i(94, 77), 4],
	[24, Vector2i(94, 77), 4],
	[25, Vector2i(99, 82), 4],
	[26, Vector2i(99, 82), 4],
	[31, Vector2i(114, 97), 5],
	[32, Vector2i(114, 97), 5],
	[33, Vector2i(119, 102), 5],
	[34, Vector2i(119, 102), 5],
	[39, Vector2i(120, 117), 5],
	[40, Vector2i(120, 117), 5],
	[41, Vector2i(120, 120), 5],
	[42, Vector2i(120, 120), 5],
	[1000, Vector2i(120, 120), 5],
	[9223372036854775807, Vector2i(120, 120), 5]
])):
	# arrange
	var level_index = parameters[0]
	var expected_size = parameters[1]
	var expected_splits = parameters[2]

	# act
	var level_config = DungeonGenerator.new().create_floor_config(level_index)

	# assert
	assert_eq(level_config.size, expected_size)
	assert_eq(level_config.splits, expected_splits)
	assert_eq(level_config.level, level_index)
	assert_ne(level_config.seed_value, GameSession.NO_SEED)


func test_procedural_split_thresholds_require_both_dimensions(parameters = use_parameters([
	[Vector2i(40, 23), 3],
	[Vector2i(48, 32), 3],
	[Vector2i(49, 31), 3],
	[Vector2i(49, 32), 4],
	[Vector2i(99, 80), 4],
	[Vector2i(100, 79), 4],
	[Vector2i(100, 80), 5],
	[Vector2i(120, 120), 5]
])):
	# arrange
	var level_size = parameters[0]
	var expected_splits = parameters[1]

	# act
	var splits = GameSession.procedural_game_session._get_splits_for_size(level_size)

	# assert
	assert_eq(splits, expected_splits)


func test_marked_enemies_and_items_are_reported_per_level():
	# arrange
	_start_goblin_run()
	GameSession.mark_procedural_enemy_cleared(1, 2)
	GameSession.mark_procedural_item_picked_up(1, 3)

	# act
	var cleared = GameSession.is_procedural_enemy_cleared(1, 2)

	# assert
	assert_true(cleared)
	assert_true(GameSession.is_procedural_item_picked_up(1, 3))
	assert_false(GameSession.is_procedural_enemy_cleared(1, 3))
	assert_false(GameSession.is_procedural_enemy_cleared(2, 2))
	assert_false(GameSession.is_procedural_item_picked_up(1, 2))


func test_start_procedural_run_forgets_cleared_content():
	# arrange
	_start_goblin_run()
	GameSession.mark_procedural_enemy_cleared(1, 2)
	GameSession.mark_procedural_item_picked_up(1, 3)

	# act
	GameSession.start_procedural_run()

	# assert
	assert_null(GameSession.procedural_game_session.dungeon)
	assert_false(GameSession.procedural_game_session.dungeons[0].is_enemy_cleared(1, 2))
	assert_false(GameSession.procedural_game_session.dungeons[0].is_item_picked_up(1, 3))


func test_reset_forgets_cleared_content():
	# arrange
	_start_goblin_run()
	GameSession.mark_procedural_enemy_cleared(1, 2)

	# act
	GameSession.reset()

	# assert
	assert_null(GameSession.procedural_game_session.dungeon)


func test_floor_progress_is_isolated_between_dungeons():
	# arrange
	var session := ProceduralGameSession.new()
	var first := DungeonGenerator.new().generate_dungeon()
	var second := DungeonGenerator.new().generate_dungeon()
	session.dungeon = first
	session.mark_enemy_cleared(1, 2)
	session.mark_item_picked_up(1, 3)
	session.dungeon = second

	# act
	var cleared := session.is_enemy_cleared(1, 2)

	# assert
	assert_false(cleared)
	assert_false(session.is_item_picked_up(1, 3))
	assert_true(first.is_enemy_cleared(1, 2))
	assert_true(first.is_item_picked_up(1, 3))


func test_procedural_clear_bonus_uses_bounded_split_tiers(parameters = use_parameters([
	[-1, 500],
	[3, 500],
	[4, 1000],
	[5, 2000],
	[9223372036854775807, 2000]
])):
	# arrange
	var splits: int = parameters[0]
	var expected_bonus: int = parameters[1]

	# act
	var bonus = GameSession.get_procedural_clear_bonus(splits)

	# assert
	assert_eq(bonus, expected_bonus)


func test_reset_clears_procedural_level_configurations():
	# arrange
	GameSession.procedural_game_session.start_procedural_run()
	GameSession.procedural_game_session.select_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)
	GameSession.procedural_game_session.get_procedural_floor_config(2)
	GameSession.procedural_game_session.procedural_level = 2

	# act
	GameSession.reset()

	# assert
	assert_eq(GameSession.procedural_game_session.procedural_level, ProceduralGameSession.FIRST_PROCEDURAL_LEVEL)
	assert_null(GameSession.procedural_game_session.dungeon)


func _start_goblin_run() -> void:
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)


func test_simulation_running_when_display_state_is_none():
	# arrange
	GameSession.display_state = GameSession.DisplayState.NONE
	
	# act
	var running = GameSession.is_simulation_running()
	
	# assert
	assert_true(running)


func test_simulation_not_running_during_quiz_dialog():
	# arrange
	GameSession.display_state = GameSession.DisplayState.QUIZ_DIALOG
	
	# act
	var running = GameSession.is_simulation_running()
	
	# assert
	assert_false(running)


func test_simulation_not_running_during_pause_menu():
	# arrange
	GameSession.display_state = GameSession.DisplayState.PAUSE_MENU
	
	# act
	var running = GameSession.is_simulation_running()
	
	# assert
	assert_false(running)


func test_simulation_not_running_during_quest_log():
	# arrange
	GameSession.display_state = GameSession.DisplayState.QUEST_LOG
	
	# act
	var running = GameSession.is_simulation_running()
	
	# assert
	assert_false(running)


func test_simulation_not_running_during_character_sheet():
	# arrange
	GameSession.display_state = GameSession.DisplayState.CHARACTER_SHEET
	
	# act
	var running = GameSession.is_simulation_running()
	
	# assert
	assert_false(running)


func test_simulation_running_changed_emits_false_when_dialog_opens():
	# arrange
	watch_signals(GameSession)
	
	# act
	GameSession.display_state = GameSession.DisplayState.QUIZ_DIALOG
	
	# assert
	assert_signal_emitted_with_parameters(GameSession, "simulation_running_changed", [false])


func test_simulation_running_changed_emits_true_when_returning_to_none():
	# arrange
	GameSession.display_state = GameSession.DisplayState.QUIZ_DIALOG
	watch_signals(GameSession)
	
	# act
	GameSession.display_state = GameSession.DisplayState.NONE
	
	# assert
	assert_signal_emitted_with_parameters(GameSession, "simulation_running_changed", [true])


func test_reset_leaves_the_simulation_running():
	# arrange
	GameSession.display_state = GameSession.DisplayState.QUIZ_DIALOG
	
	# act
	GameSession.reset()
	var running = GameSession.is_simulation_running()
	
	# assert
	assert_true(running)


func test_toggle_game_mode_switches_to_timed_run():
	# arrange
	GameSession.game_mode = GameSession.GameMode.NORMAL
	
	# act
	GameSession.toggle_game_mode()
	
	# assert
	assert_eq(GameSession.game_mode, GameSession.GameMode.TIMED_RUN)


func test_toggle_game_mode_switches_back_to_normal():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	
	# act
	GameSession.toggle_game_mode()
	
	# assert
	assert_eq(GameSession.game_mode, GameSession.GameMode.NORMAL)


func test_is_timed_run_reflects_the_game_mode():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	
	# act
	var timed_run = GameSession.is_timed_run()
	
	# assert
	assert_true(timed_run)


func test_is_timed_run_false_in_normal_mode():
	# arrange
	GameSession.game_mode = GameSession.GameMode.NORMAL
	
	# act
	var timed_run = GameSession.is_timed_run()
	
	# assert
	assert_false(timed_run)


func test_start_run_sets_the_remaining_time():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.run_duration_seconds = 120.0
	
	# act
	GameSession.start_run()
	
	# assert
	assert_eq(GameSession.run_time_left, 120.0)


func test_start_run_activates_the_run():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	
	# act
	GameSession.start_run()
	
	# assert
	assert_true(GameSession.run_active)


func test_start_run_does_nothing_in_normal_mode():
	# arrange
	GameSession.game_mode = GameSession.GameMode.NORMAL
	
	# act
	GameSession.start_run()
	
	# assert
	assert_false(GameSession.run_active)


func test_stop_run_deactivates_the_run():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.start_run()
	
	# act
	GameSession.stop_run()
	
	# assert
	assert_false(GameSession.run_active)


func _create_boss() -> Enemy:
	var boss: Enemy = autofree(Enemy.new())
	boss.stats = EnemyStats.new()
	boss.stats.category = EnemyStats.Category.BOSS
	boss.stats.name = "Goblin-Hauptmann"
	boss.stats.level = 3
	return boss


func test_process_decreases_the_remaining_time():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.start_run()
	
	# act
	GameSession._process(1.0)
	
	# assert
	assert_eq(GameSession.run_time_left, GameSession.run_duration_seconds - 1.0)


func test_process_does_not_decrease_while_a_dialog_is_shown():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.start_run()
	GameSession.display_state = GameSession.DisplayState.QUIZ_DIALOG
	
	# act
	GameSession._process(1.0)
	
	# assert
	assert_eq(GameSession.run_time_left, GameSession.run_duration_seconds)


func test_run_time_expired_is_emitted_once_when_time_reaches_zero():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.run_duration_seconds = 1.0
	GameSession.start_run()
	watch_signals(GameSession)
	
	# act
	GameSession._process(1.0)
	
	# assert
	assert_signal_emit_count(GameSession, "run_time_expired", 1)


func test_reset_clears_the_run_time_left():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.start_run()
	
	# act
	GameSession.reset()
	
	# assert
	assert_eq(GameSession.run_time_left, 0.0)


func test_reset_deactivates_the_run():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.start_run()
	
	# act
	GameSession.reset()
	
	# assert
	assert_false(GameSession.run_active)


func test_reset_keeps_the_game_mode():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	
	# act
	GameSession.reset()
	
	# assert
	assert_eq(GameSession.game_mode, GameSession.GameMode.TIMED_RUN)
