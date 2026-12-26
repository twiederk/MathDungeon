extends GutTest

const PROC_GEN_WORLD_SCENE = preload("res://procedural/proc_gen_world.tscn")


class WorldWithoutAutoGeneration:
	extends ProcGenWorld

	func _ready() -> void:
		pass


class SingleBossDungeonGenerator:
	extends DungeonGenerator

	func generate_dungeon(
		_catalog: Array[PackedScene] = EnemyGenerator.ENEMY_CATALOG,
		dungeon_id: String = ""
	) -> Dungeon:
		var catalog: Array[PackedScene] = [EnemyGenerator.GOBLIN_BOSS_5_SCENE]
		return super.generate_dungeon(catalog, dungeon_id)


var original_procedural_session: ProceduralGameSession


func before_each():
	original_procedural_session = GameSession.procedural_game_session
	GameSession.procedural_game_session = ProceduralGameSession.new()
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)


func after_each():
	GameSession.world_seed = GameSession.NO_SEED
	GameSession.run_type = GameSession.RunType.CLASSIC
	GameSession.game_mode = GameSession.GameMode.NORMAL
	GameSession.stop_run()
	GameSession.procedural_game_session.reset_procedural_progression()
	GameSession.procedural_game_session = original_procedural_session
	AchievementManager.reset()


func test_get_world_title_uses_current_level(parameters = use_parameters([
	[1, "Ebene 1"],
	[2, "Ebene 2"]
])):
	# arrange
	var world = autofree(ProcGenWorld.new())
	world.world_title = "Ignored authored title"
	GameSession.set_procedural_level(parameters[0])

	# act
	var title = world._get_world_title()

	# assert
	assert_eq(title, parameters[1])


func test_get_world_title_updates_when_returning_to_first_level():
	# arrange
	var world = autofree(ProcGenWorld.new())
	GameSession.set_procedural_level(2)
	GameSession.set_procedural_level(1)

	# act
	var title = world._get_world_title()

	# assert
	assert_eq(title, "Ebene 1")


func test_player_default_speed_is_unchanged():
	# arrange
	var player = autofree(Player.new())

	# act
	var speed = player._speed()

	# assert
	assert_eq(speed, 200.0)


func test_world_player_uses_reduced_speed():
	# arrange
	var world = autofree(PROC_GEN_WORLD_SCENE.instantiate())
	var player = world.get_node("Player")

	# act
	var speed = player._speed()

	# assert
	assert_eq(speed, 120.0)


func test_resolve_seed_prefers_the_exported_seed():
	# arrange
	var world = autofree(ProcGenWorld.new())
	world.seed_value = 4711
	GameSession.world_seed = 1234
	
	# act
	var resolved_seed = world._resolve_seed()
	
	# assert
	assert_eq(resolved_seed, 4711)


func test_resolve_seed_uses_the_session_seed():
	# arrange
	var world = autofree(ProcGenWorld.new())
	world.seed_value = GameSession.NO_SEED
	_set_floor_config(1, FloorConfig.new(1234, Vector2i(80, 80), 3))
	
	# act
	var resolved_seed = world._resolve_seed()
	
	# assert
	assert_eq(resolved_seed, 1234)


func test_resolve_level_config_uses_the_session_level_size():
	# arrange
	var world = autofree(ProcGenWorld.new())
	var size := Vector2i(60, 60)
	_set_floor_config(1, FloorConfig.new(1234, size, 3))

	# act
	var level_config = world._resolve_level_config()

	# assert
	assert_eq(level_config.size, size)
	assert_eq(level_config.seed_value, 1234)
	assert_eq(level_config.splits, 3)


func test_resolve_level_config_seed_override_does_not_change_the_session_configuration():
	# arrange
	var world = autofree(ProcGenWorld.new())
	world.seed_value = 4711
	_set_floor_config(1, FloorConfig.new(1234, Vector2i(60, 60), 3))

	# act
	var level_config = world._resolve_level_config()

	# assert
	assert_eq(level_config.seed_value, 4711)
	assert_eq(GameSession.get_procedural_floor_config(1).seed_value, 1234)


func test_resolve_seed_is_stable_across_worlds():
	# arrange
	var first_world = autofree(ProcGenWorld.new())
	var second_world = autofree(ProcGenWorld.new())
	var first_seed = first_world._resolve_seed()
	
	# act
	var second_seed = second_world._resolve_seed()
	
	# assert
	assert_eq(second_seed, first_seed)


func test_world_generation_uses_the_session_level_size():
	# arrange
	var size := Vector2i(60, 60)
	_set_floor_config(1, FloorConfig.new(1234, size, 4))
	var world = _create_world_for_generation()
	var level_config = world._resolve_level_config()

	# act
	world.generate_world(level_config)

	# assert
	assert_eq(world.dungeon_floor.root_node.size, size)
	assert_eq(_branch_depth(world.dungeon_floor.root_node), 5)


func test_world_places_stairs_at_dungeon_endpoints():
	# arrange
	_set_floor_config(1, FloorConfig.new(1234, Vector2i(60, 60), 3))
	var world = _create_world_for_generation()
	var level_config = world._resolve_level_config()

	# act
	world.generate_world(level_config)

	# assert
	var stairs_up = world.get_node("Locations/StairsUp")
	var stairs_down = world.get_node("Locations/StairsDown")
	var expected_up_position = world.tile_map_layer.to_global(world.tile_map_layer.map_to_local(world.dungeon_floor.start_position))
	var expected_down_position = world.tile_map_layer.to_global(world.tile_map_layer.map_to_local(world.dungeon_floor.end_position))
	assert_eq(stairs_up.global_position, expected_up_position)
	assert_eq(stairs_down.global_position, expected_down_position)


func test_final_floor_has_no_down_stair_node_and_spawns_at_up_stairs():
	# arrange
	GameSession.set_procedural_level(7)
	GameSession.set_procedural_spawn_at_end(true)
	var world = _create_world_for_generation()
	var level_config := FloorConfig.new(4711, Vector2i(44, 27), 3, 7)

	# act
	world.generate_world(level_config)

	# assert
	assert_null(world.get_node_or_null("Locations/StairsDown"))
	assert_null(world.stairs_down)
	assert_false(world.dungeon_floor.has_stairs_down())
	assert_eq(world.player.global_position, world.stairs_up.global_position)
	var final_boss := _find_boss(world, EnemyGenerator.GOBLIN_BOSS_7_SCENE)
	assert_not_null(final_boss)
	if final_boss != null:
		assert_eq(final_boss.position, world._world_position(Vector2(world.dungeon_floor.end_position)))


func test_intermediate_boss_floor_can_be_left_without_defeating_boss():
	# arrange
	GameSession.set_procedural_level(5)
	var world = _create_world_for_generation()
	world.generate_world(FloorConfig.new(4711, Vector2i(44, 27), 3, 5))
	var boss := _find_boss(world, EnemyGenerator.GOBLIN_BOSS_5_SCENE)

	# act
	var should_end_run := world._handle_stair_transition(true)

	# assert
	assert_not_null(world.stairs_down)
	assert_not_null(boss)
	assert_false(should_end_run)
	assert_eq(GameSession.get_procedural_level(), 6)


func test_generated_boss_floor_registers_its_boss_quest():
	# arrange
	GameSession.set_procedural_level(3)
	var world := _create_world_for_generation()

	# act
	world.generate_world(FloorConfig.new(4711, Vector2i(44, 27), 3, 3))

	# assert
	var boss := _find_chief(world)
	assert_not_null(boss)
	assert_eq(4, AchievementManager.generated_boss_quests.size())
	if boss != null:
		assert_eq(
			"generated_boss_goblin_3",
			boss.get_meta(AchievementManager.GENERATED_BOSS_ACHIEVEMENT_META)
		)


func test_generated_floor_without_boss_does_not_add_boss_quest():
	# arrange
	GameSession.set_procedural_level(2)
	var world := _create_world_for_generation()

	# act
	world.generate_world(FloorConfig.new(4711, Vector2i(44, 27), 3, 2))

	# assert
	assert_eq(4, AchievementManager.generated_boss_quests.size())


func test_revisiting_floor_registers_a_cleared_boss_quest_once():
	# arrange
	GameSession.set_procedural_level(3)
	var first := _create_world_for_generation()
	first.generate_world(FloorConfig.new(4711, Vector2i(44, 27), 3, 3))
	var boss := _find_chief(first)
	var boss_index: int = boss.get_meta(ProcGenWorld.GENERATED_INDEX_META)
	GameSession.mark_procedural_enemy_cleared(3, boss_index)
	var revisited := _create_world_for_generation()

	# act
	revisited.generate_world(FloorConfig.new(4711, Vector2i(44, 27), 3, 3))

	# assert
	assert_null(_find_chief(revisited))
	assert_eq(4, AchievementManager.generated_boss_quests.size())


func test_world_uses_progression_size_and_splits(parameters = use_parameters([
	[1, Vector2i(39, 22), 3, ProcGenWorld.SAND_TERRAIN_ID],
	[2, Vector2i(39, 22), 3, ProcGenWorld.SAND_TERRAIN_ID],
	[3, Vector2i(44, 27), 3, ProcGenWorld.SAND_TERRAIN_ID]
])):
	# arrange
	var expected_size = parameters[1]
	var expected_depth = parameters[2] + 1
	GameSession.set_procedural_level(parameters[0])
	var world = _create_world_for_generation()
	world.seed_value = 4711
	var level_config = world._resolve_level_config()

	# act
	world.generate_world(level_config)

	# assert
	assert_eq(world.dungeon_floor.root_node.size, expected_size)
	assert_eq(_branch_depth(world.dungeon_floor.root_node), expected_depth)
	assert_ne(world.stairs_up.global_position, world.stairs_down.global_position)
	assert_eq(world.player.global_position, world.stairs_up.global_position)
	assert_has(world.dungeon_floor.floor_arr, world.dungeon_floor.stairs_up_position)
	assert_has(world.dungeon_floor.floor_arr, world.dungeon_floor.stairs_down_position)
	var floor_tile_data = world.tile_map_layer.get_cell_tile_data(world.dungeon_floor.stairs_up_position)
	assert_not_null(floor_tile_data)
	if floor_tile_data != null:
		assert_eq(floor_tile_data.terrain, parameters[3])
	assert_eq(world.dungeon_floor.id, "dungeon_procedural")
	assert_gt(world.dungeon_floor.enemies.size(), 0)
	for enemy in world.dungeon_floor.enemies:
		assert_eq(enemy.location, world.dungeon_floor.id)
		assert_true(enemy.scene_file_path in _enemy_pool_paths(level_config) or (
			level_config.level == 3 and enemy.scene_file_path == EnemyGenerator.GOBLIN_BOSS_3_SCENE.resource_path
		))


func _enemy_pool_paths(level_config: FloorConfig) -> Array[String]:
	var paths: Array[String] = []
	var generator := EnemyGenerator.new()
	for tier in [Generator.Tier.EASY, Generator.Tier.MEDIUM, Generator.Tier.HARD]:
		for enemy_scene in generator._get_enemy_pool(level_config.level, tier):
			paths.append(enemy_scene.resource_path)
	return paths


func test_location_setup_uses_the_generated_visit_bonus():
	# arrange
	var world = _create_world_for_generation()
	var level_config = FloorConfig.new(4711, Vector2i(40, 23), 4)
	world.generate_world(level_config)
	GameSession.set_procedural_level(41)

	# act
	world._setup_locations()

	# assert
	assert_eq(world.dungeon_floor.id, "dungeon_procedural")
	assert_eq(AchievementManager._locations[world.dungeon_floor.id].remaining_enemies.size(), world.dungeon_floor.enemies.size())
	assert_eq(AchievementManager._locations[world.dungeon_floor.id].bonus, 1000)


func test_remembered_enemy_and_item_are_not_placed():
	# arrange
	_set_floor_config(1, FloorConfig.new(1234, Vector2i(60, 60), 3))
	var reference = _create_world_for_generation()
	reference.generate_world(reference._resolve_level_config())
	var enemy_count = reference.enemies_root.get_child_count()
	var item_count = reference.items_root.get_child_count()
	GameSession.mark_procedural_enemy_cleared(1, 0)
	GameSession.mark_procedural_item_picked_up(1, 0)
	var world = _create_world_for_generation()

	# act
	world.generate_world(world._resolve_level_config())

	# assert
	assert_eq(world.enemies_root.get_child_count(), enemy_count - 1)
	assert_eq(world.items_root.get_child_count(), item_count - 1)
	for enemy in world.enemies_root.get_children():
		assert_ne(enemy.get_meta("generated_index"), 0)
	for item in world.items_root.get_children():
		assert_ne(item.get_meta("generated_index"), 0)


func test_planned_floor_revisit_preserves_layout_content_and_boss_quest():
	# arrange
	seed(4711)
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)
	GameSession.set_procedural_level(3)
	var planned := GameSession.procedural_game_session.dungeon.get_floor_config(3)
	var first := _create_world_for_generation()
	first.generate_world(first._resolve_level_config())
	var chief := _find_chief(first)
	var chief_index: int = chief.get_meta(ProcGenWorld.GENERATED_INDEX_META)
	var enemy_signatures := _generated_signatures(first.enemies_root)
	var item_signatures := _generated_signatures(first.items_root)
	var item_index: int = item_signatures.keys()[0]
	AchievementManager.track_enemy_defeat(chief)
	chief.defeated.emit(chief)
	GameSession.mark_procedural_item_picked_up(3, item_index)
	enemy_signatures.erase(chief_index)
	item_signatures.erase(item_index)
	first._handle_stair_transition(true)
	first._handle_stair_transition(false)
	var revisited := _create_world_for_generation()

	# act
	revisited.generate_world(revisited._resolve_level_config())

	# assert
	assert_eq(first.seed_value, planned.seed_value)
	assert_eq(revisited.seed_value, planned.seed_value)
	assert_eq(revisited.dungeon_floor.floor_arr, first.dungeon_floor.floor_arr)
	assert_eq(_generated_signatures(revisited.enemies_root), enemy_signatures)
	assert_eq(_generated_signatures(revisited.items_root), item_signatures)
	assert_null(_find_chief(revisited))
	assert_eq(AchievementManager.generated_boss_quests.size(), 4)
	assert_eq(AchievementManager.unlocked_achievements.size(), 1)
	var quest_log := QuestLog.new()
	assert_eq(quest_log.get_progress(quest_log.quests[2]), Vector2i(1, first.dungeon_floor.enemies.size()))
	assert_eq(GameSession.get_procedural_level(), 3)
	assert_eq(revisited.player.global_position, revisited.stairs_down.global_position)


func test_generated_floor_records_enemy_count_for_its_quest():
	# arrange
	var world := _create_world_for_generation()

	# act
	world.generate_world(world._resolve_level_config())

	# assert
	var quest_log := QuestLog.new()
	var floor_quest := quest_log.quests[0]
	assert_eq(quest_log.get_progress(floor_quest), Vector2i(0, world.dungeon_floor.enemies.size()))
	assert_eq(quest_log.get_status(quest_log.quests[1]), QuestLog.Status.OPEN)
	assert_eq(quest_log.get_progress(quest_log.quests[1]), Vector2i(0, -1))


func test_world_uses_selected_dungeon_catalog_and_planned_boss(selection = use_parameters([0, 1])):
	# arrange
	var session: ProceduralGameSession = GameSession.procedural_game_session
	GameSession.start_procedural_run()
	var dungeon_id := ProceduralGameSession.GOBLIN_DUNGEON_ID if selection == 0 else ProceduralGameSession.SLIME_DUNGEON_ID
	GameSession.select_procedural_dungeon(dungeon_id)
	GameSession.set_procedural_level(3)
	var world := _create_world_for_generation()
	world.seed_value = 4711
	var expected_folder := "goblins" if selection == 0 else "slimes"
	var boss_scene: PackedScene = EnemyGenerator.GOBLIN_BOSS_3_SCENE if selection == 0 else EnemyGenerator.SLIME_CATALOG.back()
	var expected_achievement_id := "generated_boss_%s_3" % session.dungeon.dungeon_id

	# act
	world.generate_world(world._resolve_level_config())

	# assert
	var boss := _find_boss(world, boss_scene)
	assert_not_null(boss)
	assert_eq(
		boss.get_meta(AchievementManager.GENERATED_BOSS_ACHIEVEMENT_META),
		expected_achievement_id
	)
	assert_eq(world.stairs_down == null, selection == 1)
	for enemy in world.enemies_root.get_children():
		assert_true(enemy.scene_file_path.begins_with("res://procedural/enemies/%s/" % expected_folder))
	assert_eq(session.dungeon.get_floor_enemy_count(3), world.dungeon_floor.enemies.size())


func test_custom_dungeon_catalog_does_not_spawn_unplanned_boss():
	# arrange
	_start_single_boss_dungeon()
	GameSession.set_procedural_level(3)
	var world := _create_world_for_generation()

	# act
	world.generate_world(world._resolve_level_config())

	# assert
	assert_true(world.dungeon_floor.boss_enemy_indices.is_empty())
	assert_eq(AchievementManager.generated_boss_quests.size(), 2)
	assert_eq(AchievementManager.generated_boss_quests[0].id, "generated_boss_goblin_5")
	assert_eq(AchievementManager.generated_boss_quests[1].id, "generated_boss_slime_5")


func test_custom_dungeon_catalog_spawns_and_links_planned_final_boss():
	# arrange
	_start_single_boss_dungeon()
	GameSession.set_procedural_level(5)
	var world := _create_world_for_generation()

	# act
	world.generate_world(world._resolve_level_config())

	# assert
	var boss := _find_boss(world, EnemyGenerator.GOBLIN_BOSS_5_SCENE)
	assert_not_null(boss)
	assert_eq(
		boss.get_meta(AchievementManager.GENERATED_BOSS_ACHIEVEMENT_META),
		"generated_boss_goblin_5"
	)
	assert_null(world.stairs_down)


func test_undefeated_chief_returns_after_floor_transition():
	# arrange
	GameSession.set_procedural_level(3)
	_set_floor_config(3, FloorConfig.new(4711, Vector2i(44, 27), 3, 3))
	var first := _create_world_for_generation()
	first.generate_world(first._resolve_level_config())
	var chief := _find_chief(first)
	var chief_index = chief.get_meta(ProcGenWorld.GENERATED_INDEX_META)
	var chief_position := chief.position
	first._handle_stair_transition(true)
	first._handle_stair_transition(false)
	var revisited := _create_world_for_generation()

	# act
	revisited.generate_world(revisited._resolve_level_config())

	# assert
	var returned_chief := _find_chief(revisited)
	assert_not_null(returned_chief)
	if returned_chief != null:
		assert_eq(returned_chief.position, chief_position)
		assert_eq(returned_chief.get_meta(ProcGenWorld.GENERATED_INDEX_META), chief_index)


func test_defeated_chief_stays_gone_and_other_content_keeps_its_state():
	# arrange
	GameSession.set_procedural_level(3)
	_set_floor_config(3, FloorConfig.new(4711, Vector2i(44, 27), 3, 3))
	var first := _create_world_for_generation()
	first.generate_world(first._resolve_level_config())
	var chief := _find_chief(first)
	var chief_index: int = chief.get_meta(ProcGenWorld.GENERATED_INDEX_META)
	var enemy_signatures := _generated_signatures(first.enemies_root)
	var item_signatures := _generated_signatures(first.items_root)
	var other_enemy_index: int = -1
	for index in enemy_signatures:
		if index != chief_index:
			other_enemy_index = index
			break
	var item_index: int = item_signatures.keys()[0]
	chief.defeated.emit(chief)
	GameSession.mark_procedural_enemy_cleared(3, other_enemy_index)
	GameSession.mark_procedural_item_picked_up(3, item_index)
	enemy_signatures.erase(chief_index)
	enemy_signatures.erase(other_enemy_index)
	item_signatures.erase(item_index)
	first._handle_stair_transition(true)
	first._handle_stair_transition(false)
	var revisited := _create_world_for_generation()

	# act
	revisited.generate_world(revisited._resolve_level_config())

	# assert
	assert_ne(other_enemy_index, -1)
	assert_null(_find_chief(revisited))
	assert_eq(_generated_signatures(revisited.enemies_root), enemy_signatures)
	assert_eq(_generated_signatures(revisited.items_root), item_signatures)


func test_undefeated_final_boss_returns_after_floor_transition():
	# arrange
	GameSession.set_procedural_level(7)
	_set_floor_config(7, FloorConfig.new(
		4711,
		Vector2i(44, 27),
		3,
		7
	))
	_set_floor_config(6, FloorConfig.new(
		4711,
		Vector2i(44, 27),
		3,
		6
	))
	var first := _create_world_for_generation()
	first.generate_world(first._resolve_level_config())
	var boss := _find_boss(first, EnemyGenerator.GOBLIN_BOSS_7_SCENE)
	var boss_index: int = boss.get_meta(ProcGenWorld.GENERATED_INDEX_META)
	var boss_position := boss.position
	first._handle_stair_transition(false)
	var intermediate := _create_world_for_generation()
	intermediate.generate_world(intermediate._resolve_level_config())
	intermediate._handle_stair_transition(true)
	var revisited := _create_world_for_generation()

	# act
	revisited.generate_world(revisited._resolve_level_config())

	# assert
	var returned_boss := _find_boss(revisited, EnemyGenerator.GOBLIN_BOSS_7_SCENE)
	assert_not_null(returned_boss)
	if returned_boss != null:
		assert_eq(returned_boss.position, boss_position)
		assert_eq(returned_boss.get_meta(ProcGenWorld.GENERATED_INDEX_META), boss_index)


func test_defeated_final_boss_stays_gone_and_other_content_keeps_its_state():
	# arrange
	GameSession.set_procedural_level(7)
	_set_floor_config(7, FloorConfig.new(
		4711,
		Vector2i(44, 27),
		3,
		7
	))
	_set_floor_config(6, FloorConfig.new(
		4711,
		Vector2i(44, 27),
		3,
		6
	))
	var first := _create_world_for_generation()
	first.generate_world(first._resolve_level_config())
	var boss := _find_boss(first, EnemyGenerator.GOBLIN_BOSS_7_SCENE)
	var boss_index: int = boss.get_meta(ProcGenWorld.GENERATED_INDEX_META)
	var enemy_signatures := _generated_signatures(first.enemies_root)
	var item_signatures := _generated_signatures(first.items_root)
	var other_enemy_index: int = -1
	for index in enemy_signatures:
		if index != boss_index:
			other_enemy_index = index
			break
	var item_index: int = item_signatures.keys()[0]
	boss.defeated.emit(boss)
	GameSession.mark_procedural_enemy_cleared(7, other_enemy_index)
	GameSession.mark_procedural_item_picked_up(7, item_index)
	enemy_signatures.erase(boss_index)
	enemy_signatures.erase(other_enemy_index)
	item_signatures.erase(item_index)
	first._handle_stair_transition(false)
	var intermediate := _create_world_for_generation()
	intermediate.generate_world(intermediate._resolve_level_config())
	intermediate._handle_stair_transition(true)
	var revisited := _create_world_for_generation()

	# act
	revisited.generate_world(revisited._resolve_level_config())

	# assert
	assert_ne(other_enemy_index, -1)
	assert_null(_find_boss(revisited, EnemyGenerator.GOBLIN_BOSS_7_SCENE))
	assert_eq(_generated_signatures(revisited.enemies_root), enemy_signatures)
	assert_eq(_generated_signatures(revisited.items_root), item_signatures)


func test_revisited_floor_has_only_the_generated_boss_quest():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	GameSession.set_procedural_level(3)
	_set_floor_config(3, FloorConfig.new(
		4711,
		Vector2i(44, 27),
		3,
		3
	))
	_set_floor_config(2, FloorConfig.new(
		4711,
		Vector2i(44, 27),
		3,
		2
	))
	var first := _create_world_for_generation()
	first.generate_world(first._resolve_level_config())
	var boss_index: int = first.dungeon_floor.boss_enemy_indices[0]
	GameSession.mark_procedural_enemy_cleared(3, boss_index)
	first._handle_stair_transition(false)
	var intermediate := _create_world_for_generation()
	intermediate.generate_world(intermediate._resolve_level_config())
	intermediate._handle_stair_transition(true)
	var revisited := _create_world_for_generation()

	# act
	revisited.generate_world(revisited._resolve_level_config())

	# assert
	assert_has(revisited.dungeon_floor.boss_enemy_indices, boss_index)
	assert_null(_find_boss(revisited, EnemyGenerator.GOBLIN_BOSS_3_SCENE))
	var quest_log := QuestLog.new()
	var boss_quests: Array[Quest] = []
	for quest in quest_log.get_quests():
		if quest.achievement_id.begins_with("generated_boss_"):
			boss_quests.append(quest)
	assert_eq(3, boss_quests.size())
	assert_eq("generated_boss_goblin_3", boss_quests[0].achievement_id)


func _find_chief(world: ProcGenWorld) -> Enemy:
	for enemy in world.enemies_root.get_children():
		if enemy.scene_file_path == EnemyGenerator.GOBLIN_BOSS_3_SCENE.resource_path:
			return enemy
	return null


func _quest_in_log(quest_log: QuestLog, id: String) -> Quest:
	for quest in quest_log.quests:
		if quest.id == id:
			return quest
	fail_test("No quest with id '%s'" % id)
	return null


func _generated_signatures(root: Node) -> Dictionary:
	var signatures := {}
	for content in root.get_children():
		signatures[content.get_meta(ProcGenWorld.GENERATED_INDEX_META)] = [content.scene_file_path, content.position]
	return signatures


func test_defeated_generated_enemy_is_remembered():
	# arrange
	_set_floor_config(1, FloorConfig.new(1234, Vector2i(60, 60), 3))
	var world = _create_world_for_generation()
	world.generate_world(world._resolve_level_config())
	var enemy = world.enemies_root.get_child(0)
	var index = enemy.get_meta("generated_index")

	# act
	enemy.defeated.emit(enemy)

	# assert
	assert_true(GameSession.is_procedural_enemy_cleared(1, index))


func test_defeated_enemy_without_index_is_ignored():
	# arrange
	var world = autofree(ProcGenWorld.new())
	var loot_enemy = autofree(Enemy.new())

	# act
	world._on_generated_enemy_defeated(loot_enemy)

	# assert
	assert_false(GameSession.is_procedural_enemy_cleared(1, 0))


func test_picked_up_item_that_is_freed_is_remembered():
	# arrange
	var world = autofree(ProcGenWorld.new())
	var item = add_child_autofree(ItemScene.new())
	item.set_meta("generated_index", 4)
	item.queue_free()

	# act
	world._on_item_picked_up(item)

	# assert
	assert_true(GameSession.is_procedural_item_picked_up(1, 4))


func test_picked_up_item_that_stays_is_not_remembered():
	# arrange
	var world = autofree(ProcGenWorld.new())
	var item = add_child_autofree(ItemScene.new())
	item.set_meta("generated_index", 4)

	# act
	world._on_item_picked_up(item)

	# assert
	assert_false(GameSession.is_procedural_item_picked_up(1, 4))


func test_picked_up_item_without_index_is_ignored():
	# arrange
	var world = autofree(ProcGenWorld.new())
	var item = add_child_autofree(ItemScene.new())

	# act
	world._on_item_picked_up(item)

	# assert
	assert_false(GameSession.is_procedural_item_picked_up(1, 0))


func _create_world_for_generation() -> ProcGenWorld:
	var world = PROC_GEN_WORLD_SCENE.instantiate()
	world.set_script(WorldWithoutAutoGeneration)
	return add_child_autofree(world)


func _set_floor_config(index: int, config: FloorConfig) -> void:
	var dungeon := GameSession.procedural_game_session.dungeon
	var configs: Array[FloorConfig] = []
	for floor_index in range(1, dungeon.get_floor_count() + 1):
		configs.append(config if floor_index == index else dungeon.get_floor_config(floor_index))
	var updated_dungeon := Dungeon.new(configs)
	updated_dungeon.dungeon_id = dungeon.dungeon_id
	GameSession.procedural_game_session.dungeon = updated_dungeon


func _start_single_boss_dungeon() -> void:
	var original_generator := GameSession.procedural_game_session.dungeon_generator
	GameSession.procedural_game_session.dungeon_generator = SingleBossDungeonGenerator.new()
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)
	GameSession.procedural_game_session.dungeon_generator = original_generator


func _activate_stairs_and_wait(world: ProcGenWorld, goes_down: bool) -> void:
	world._on_stairs_activated(goes_down)
	await get_tree().process_frame


func _find_boss(world: ProcGenWorld, boss_scene: PackedScene) -> Enemy:
	for enemy in world.enemies_root.get_children():
		if enemy.scene_file_path == boss_scene.resource_path:
			return enemy
	return null


func test_descending_enters_the_next_planned_level():
	# arrange
	var world = autofree(ProcGenWorld.new())

	# act
	var should_end_run = world._handle_stair_transition(true)

	# assert
	assert_false(should_end_run)
	assert_eq(GameSession.procedural_game_session.procedural_level, 2)
	assert_false(GameSession.procedural_game_session.procedural_spawn_at_end)
	assert_not_null(GameSession.get_procedural_floor_config(2))


func test_descending_past_the_final_floor_does_not_change_level():
	# arrange
	GameSession.set_procedural_level(7)
	var world: ProcGenWorld = autofree(ProcGenWorld.new())
	var original_scene := get_tree().current_scene

	# act
	await _activate_stairs_and_wait(world, true)

	# assert
	assert_eq(GameSession.get_procedural_level(), 7)
	assert_eq(get_tree().current_scene, original_scene)
	assert_push_error("Dungeon floor index is outside the dungeon plan.")


func test_ascending_returns_to_previous_level_at_down_stairs():
	# arrange
	var world = autofree(ProcGenWorld.new())
	GameSession.set_procedural_level(7)
	_set_floor_config(6, FloorConfig.new(
		4711,
		Vector2i(44, 27),
		3,
		6
	))

	# act
	var should_end_run = world._handle_stair_transition(false)

	# assert
	assert_false(should_end_run)
	assert_eq(GameSession.procedural_game_session.procedural_level, 6)
	assert_true(GameSession.procedural_game_session.procedural_spawn_at_end)
	var returned_world := _create_world_for_generation()
	returned_world.generate_world(returned_world._resolve_level_config())
	assert_not_null(returned_world.stairs_down)
	assert_eq(returned_world.player.global_position, returned_world.stairs_down.global_position)


func test_arriving_from_below_spawns_at_last_room():
	# arrange
	GameSession.procedural_game_session.procedural_spawn_at_end = true
	_set_floor_config(1, FloorConfig.new(1234, Vector2i(60, 60), 3))
	var world = add_child_autofree(PROC_GEN_WORLD_SCENE.instantiate())
	world.player.global_position = Vector2.ZERO

	# act
	world._place_player()

	# assert
	assert_eq(world.player.global_position, world.stairs_down.global_position)


func test_arriving_from_above_spawns_at_first_room():
	# arrange
	GameSession.procedural_game_session.procedural_spawn_at_end = false
	_set_floor_config(1, FloorConfig.new(1234, Vector2i(60, 60), 3))
	var world = add_child_autofree(PROC_GEN_WORLD_SCENE.instantiate())
	world.player.global_position = Vector2.ZERO

	# act
	world._place_player()

	# assert
	assert_eq(world.player.global_position, world.stairs_up.global_position)


func test_spawn_stair_ignores_initial_player_entry():
	# arrange
	var stairs = autofree(ProceduralStairs.new())
	var player = autofree(Player.new())
	player.name = "Player"
	stairs.place_player(player)
	watch_signals(stairs)

	# act
	stairs._on_body_entered(player)

	# assert
	assert_signal_not_emitted(stairs, "activated")
	assert_eq(player.global_position, stairs.global_position)


func test_spawn_stair_activates_after_player_leaves_and_reenters():
	# arrange
	var stairs = autofree(ProceduralStairs.new())
	var player = autofree(Player.new())
	player.name = "Player"
	stairs.place_player(player)
	stairs._on_body_exited(player)
	watch_signals(stairs)

	# act
	stairs._on_body_entered(player)

	# assert
	assert_signal_emitted_with_parameters(stairs, "activated", [false])


func test_first_level_up_stairs_return_to_overworld_without_ending_the_run():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.start_run()
	var selected_dungeon := GameSession.procedural_game_session.dungeon
	var world := _create_world_for_generation()

	# act
	await _activate_stairs_and_wait(world, false)

	# assert
	assert_eq(get_tree().current_scene.scene_file_path, "res://locations/procedural_overworld.tscn")
	assert_true(GameSession.run_active)
	assert_same(GameSession.procedural_game_session.dungeon, selected_dungeon)
	assert_eq(GameSession.procedural_game_session.procedural_level, ProceduralGameSession.FIRST_PROCEDURAL_LEVEL)
	var overworld: Node2D = get_tree().current_scene as Node2D
	var arrival: Node2D = overworld.get_node("Locations/GoblinEntrance") as Node2D
	assert_true(arrival.get("_ignore_player_until_exit"))
	overworld.queue_free()
	await wait_process_frames(1)


func test_intermediate_up_stairs_still_load_the_previous_dungeon_floor():
	# arrange
	GameSession.set_procedural_level(2)
	var active_dungeon := GameSession.procedural_game_session.dungeon
	var world := _create_world_for_generation()

	# act
	await _activate_stairs_and_wait(world, false)

	# assert
	assert_eq(get_tree().current_scene.scene_file_path, "res://procedural/proc_gen_world.tscn")
	assert_eq(GameSession.get_procedural_level(), 1)
	assert_true(GameSession.is_procedural_spawn_at_end())
	assert_same(GameSession.procedural_game_session.dungeon, active_dungeon)
	get_tree().current_scene.queue_free()
	await wait_process_frames(1)


func _branch_depth(branch: Branch) -> int:
	if branch.is_leaf():
		return 0
	return 1 + max(_branch_depth(branch.left_child), _branch_depth(branch.right_child))
