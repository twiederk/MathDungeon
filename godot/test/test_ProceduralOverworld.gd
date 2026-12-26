extends GutTest


const PROCEDURAL_OVERWORLD_SCENE = preload("res://locations/procedural_overworld.tscn")
const DUNGEON_ENTRANCE_SCENE = preload("res://locations/dungeon_entrance.tscn")
const TRANSIENT_SCENE_PATHS := [
	"res://procedural/proc_gen_world.tscn",
	"res://locations/procedural_overworld.tscn",
	"res://gui/start_gui.tscn",
	"res://gui/name_entry_dialog.tscn",
	"res://gui/highscore_gui.tscn"
]

var original_procedural_session: ProceduralGameSession
var original_character: Character
var original_character_hit_points: int
var original_score: int


func before_each() -> void:
	original_procedural_session = GameSession.procedural_game_session
	original_character = CharacterManager.current
	original_character_hit_points = original_character.hit_points
	original_score = GameSession.score
	GameSession.procedural_game_session = ProceduralGameSession.new()
	get_tree().paused = false
	GameSession.game_mode = GameSession.GameMode.NORMAL
	GameSession.display_state = GameSession.DisplayState.NONE
	GameSession.run_active = false
	GameSession.run_time_left = 0.0
	GameSession.run_duration_seconds = GameSession.RUN_DURATION_SECONDS
	GameSession.score = 0


func after_each() -> void:
	get_tree().paused = false
	var current_scene := get_tree().current_scene
	if current_scene != null and current_scene.scene_file_path in TRANSIENT_SCENE_PATHS:
		current_scene.queue_free()
		await wait_process_frames(1)
	GameSession.procedural_game_session.reset_procedural_progression()
	GameSession.procedural_game_session = original_procedural_session
	GameSession.run_type = GameSession.RunType.CLASSIC
	GameSession.game_mode = GameSession.GameMode.NORMAL
	GameSession.display_state = GameSession.DisplayState.NONE
	GameSession.run_time_left = 0.0
	GameSession.run_duration_seconds = GameSession.RUN_DURATION_SECONDS
	GameSession.score = original_score
	GameSession.stop_run()
	CharacterManager.current = original_character
	original_character.hit_points = original_character_hit_points
	AchievementManager.reset()


func test_overworld_has_fixed_labeled_entrances_for_each_dungeon():
	# arrange
	var world = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())

	# act
	var entrances: Array[Area2D] = [
		world.call("get_dungeon_entrance", "goblin") as Area2D,
		world.call("get_dungeon_entrance", "slime") as Area2D
	]

	# assert
	assert_not_null(entrances[0])
	assert_not_null(entrances[1])
	assert_eq(entrances[0].get("dungeon_id"), "goblin")
	assert_eq(entrances[1].get("dungeon_id"), "slime")
	assert_eq(entrances[0].get("entrance_label"), "Goblin-Höhle")
	assert_eq(entrances[1].get("entrance_label"), "Schleim-Höhle")
	assert_eq(entrances[0].position, Vector2(168, 136))
	assert_eq(entrances[1].position, Vector2(472, 136))
	assert_ne(entrances[0].position, entrances[1].position)
	var tile_map: TileMapLayer = world.get_node("TileMapLayer") as TileMapLayer
	assert_eq(tile_map.get_used_rect(), Rect2i(0, 0, 40, 24))
	for path_cell in [Vector2i(20, 19), Vector2i(20, 15), Vector2i(10, 15), Vector2i(10, 8), Vector2i(29, 15), Vector2i(29, 8)]:
		assert_eq(tile_map.get_cell_source_id(path_cell), 1)
	assert_eq(
		entrances[0].get_node("Sprite2D").get("texture").get("resource_path"),
		"res://locations/dungeon_entrance.png"
	)


func test_dungeon_entrance_emits_its_identity_for_the_player():
	# arrange
	var entrance := _create_entrance("slime")
	var player: Node2D = autofree(Node2D.new())
	player.name = "Player"
	var activated_ids: Array[String] = []
	entrance.connect("activated", func(dungeon_id: String): activated_ids.append(dungeon_id))

	# act
	entrance.call("_on_body_entered", player)

	# assert
	assert_eq(activated_ids, ["slime"])


func test_each_entrance_selects_and_loads_its_matching_dungeon(parameters = use_parameters([
	[ProceduralGameSession.GOBLIN_DUNGEON_ID],
	[ProceduralGameSession.SLIME_DUNGEON_ID]
])):
	# arrange
	var dungeon_id: String = parameters[0]
	GameSession.start_procedural_run()
	var world = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	var entrance: Area2D = world.call("get_dungeon_entrance", dungeon_id) as Area2D
	var player: Node2D = autofree(Node2D.new())
	player.name = "Player"

	# act
	await _activate_entrance_and_wait(entrance, player)

	# assert
	assert_eq(get_tree().current_scene.scene_file_path, "res://procedural/proc_gen_world.tscn")
	assert_eq(GameSession.procedural_game_session.dungeon.dungeon_id, dungeon_id)
	assert_eq(GameSession.get_procedural_level(), ProceduralGameSession.FIRST_PROCEDURAL_LEVEL)


func test_active_dungeon_arrival_spawns_at_its_entrance(parameters = use_parameters([
	[ProceduralGameSession.GOBLIN_DUNGEON_ID],
	[ProceduralGameSession.SLIME_DUNGEON_ID]
])):
	# arrange
	var dungeon_id: String = parameters[0]
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(dungeon_id)
	var world = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	var arrival: Area2D = world.call("get_dungeon_entrance", dungeon_id) as Area2D
	var player: Node2D = world.get_node("Player") as Node2D

	# act
	var spawn_position := player.global_position

	# assert
	assert_eq(spawn_position, arrival.global_position)
	assert_true(arrival.get("_ignore_player_until_exit"))


func test_overworld_keeps_player_pause_and_timed_run_ui():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	var world = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())

	# act
	var ui: CanvasLayer = world.get_node("UI")

	# assert
	assert_not_null(ui.get_node("PlayerStatsSheet"))
	assert_not_null(ui.get_node("PauseGui/PauseMenu"))
	assert_true(ui.get_node("CountdownTimerWidget").visible)


func test_pause_menu_ends_the_run_through_the_existing_route():
	# arrange
	GameSession.start_procedural_run()
	GameSession.start_run()
	var world: Node2D = await _load_overworld_as_current_scene()
	var pause_menu: PauseMenu = world.get_node("UI/PauseGui/PauseMenu")
	var expected_scene := (
		"res://gui/name_entry_dialog.tscn"
		if HighscoreManager.is_highscore(GameSession.score)
		else "res://gui/start_gui.tscn"
	)
	GameSession.display_state = GameSession.DisplayState.PAUSE_MENU
	get_tree().paused = true

	# act
	await _press_pause_exit_and_wait(pause_menu)

	# assert
	assert_false(get_tree().paused)
	assert_eq(GameSession.display_state, GameSession.DisplayState.NONE)
	assert_eq(get_tree().current_scene.scene_file_path, expected_scene)


func test_timed_run_expiry_uses_the_existing_world_end_route():
	# arrange
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.run_duration_seconds = 1.0
	GameSession.start_run()
	var world: Node2D = await _load_overworld_as_current_scene()
	var expected_scene: String = world._resolve_run_end_scene()

	# act
	await _expire_timed_run_and_wait()

	# assert
	assert_false(GameSession.run_active)
	assert_eq(get_tree().current_scene.scene_file_path, expected_scene)


func test_goblin_to_slime_to_goblin_round_trip_preserves_run_state():
	# arrange
	seed(4711)
	original_character.hit_points = original_character.max_hit_points - 1
	GameSession.game_mode = GameSession.GameMode.TIMED_RUN
	GameSession.run_duration_seconds = 600.0
	GameSession.score = 1234
	GameSession.start_procedural_run()
	GameSession.start_run()
	GameSession.run_time_left = 300.0

	# act
	var round_trip: Dictionary = await _perform_goblin_slime_goblin_round_trip()

	# assert
	assert_eq(
		round_trip["scene_paths"],
		[
			"res://procedural/proc_gen_world.tscn",
			"res://locations/procedural_overworld.tscn",
			"res://procedural/proc_gen_world.tscn",
			"res://locations/procedural_overworld.tscn",
			"res://procedural/proc_gen_world.tscn"
		]
	)
	assert_ne(round_trip["goblin_seed"], round_trip["slime_seed"])
	assert_eq(round_trip["revisited_goblin_seed"], round_trip["goblin_seed"])
	assert_eq(round_trip["goblin_boss_quest_ids"], [
		"generated_boss_goblin_3",
		"generated_boss_goblin_5",
		"generated_boss_goblin_7"
	])
	assert_eq(round_trip["slime_boss_quest_ids"], ["generated_boss_slime_3"])
	assert_eq(round_trip["revisited_boss_quest_ids"], round_trip["goblin_boss_quest_ids"])
	assert_true(round_trip["goblin_enemy_cleared"])
	assert_true(round_trip["goblin_item_picked_up"])
	assert_true(round_trip["slime_enemy_cleared"])
	assert_true(round_trip["slime_item_picked_up"])
	assert_false(round_trip["revisited_goblin_enemy_present"])
	assert_false(round_trip["revisited_goblin_item_present"])
	assert_eq(GameSession.procedural_game_session.dungeon.dungeon_id, ProceduralGameSession.GOBLIN_DUNGEON_ID)
	assert_same(CharacterManager.current, original_character)
	assert_eq(CharacterManager.current.hit_points, original_character.max_hit_points - 1)
	assert_eq(GameSession.score, 1234)
	assert_true(GameSession.run_active)
	assert_eq(GameSession.game_mode, GameSession.GameMode.TIMED_RUN)
	assert_gt(GameSession.run_time_left, 0.0)
	assert_lt(GameSession.run_time_left, GameSession.run_duration_seconds)
	assert_eq(GameSession.procedural_game_session.dungeons[1].is_enemy_cleared(1, round_trip["slime_enemy_index"]), true)
	assert_eq(GameSession.procedural_game_session.dungeons[1].is_item_picked_up(1, round_trip["slime_item_index"]), true)


func test_entrance_ignores_player_arrival_until_exit():
	# arrange
	var entrance := _create_entrance("goblin")
	var player: Player = autofree(Player.new())
	player.name = "Player"
	entrance.call("place_player", player)
	watch_signals(entrance)

	# act
	entrance.call("_on_body_entered", player)

	# assert
	assert_signal_not_emitted(entrance, "activated")
	assert_eq(player.global_position, entrance.global_position)


func test_entrance_activates_again_after_player_leaves():
	# arrange
	var entrance := _create_entrance("goblin")
	var player: Player = autofree(Player.new())
	player.name = "Player"
	entrance.call("place_player", player)
	watch_signals(entrance)

	# act
	_leave_and_reenter(entrance, player)

	# assert
	assert_signal_emitted_with_parameters(entrance, "activated", ["goblin"])


func _create_entrance(dungeon_id: String) -> Area2D:
	var entrance: Area2D = DUNGEON_ENTRANCE_SCENE.instantiate()
	entrance.set("dungeon_id", dungeon_id)
	entrance.set("entrance_label", "Eingang")
	return add_child_autofree(entrance)


func _leave_and_reenter(entrance: Area2D, player: Player) -> void:
	entrance.call("_on_body_exited", player)
	entrance.call("_on_body_entered", player)


func _activate_entrance_and_wait(entrance: Area2D, player: Node2D) -> void:
	entrance.call("_on_body_entered", player)
	await wait_process_frames(2)


func _load_overworld_as_current_scene() -> Node2D:
	get_tree().change_scene_to_packed(PROCEDURAL_OVERWORLD_SCENE)
	await wait_process_frames(2)
	return get_tree().current_scene


func _press_pause_exit_and_wait(pause_menu: PauseMenu) -> void:
	pause_menu._on_start_gui_button_pressed()
	await wait_process_frames(2)


func _expire_timed_run_and_wait() -> void:
	GameSession._process(1.0)
	await wait_process_frames(2)


func _perform_goblin_slime_goblin_round_trip() -> Dictionary:
	var observed := {
		"scene_paths": []
	}
	await _load_overworld_as_current_scene()
	var overworld := get_tree().current_scene as ProceduralOverworld
	await _activate_overworld_entrance_and_wait(overworld, ProceduralGameSession.GOBLIN_DUNGEON_ID)
	var goblin_world := get_tree().current_scene as ProcGenWorld
	observed["scene_paths"].append(goblin_world.scene_file_path)
	observed["goblin_seed"] = GameSession.get_procedural_floor_config(1).seed_value
	var goblin_dungeon := GameSession.procedural_game_session.dungeon
	var goblin_enemy_index := int(goblin_world.enemies_root.get_child(0).get_meta(ProcGenWorld.GENERATED_INDEX_META))
	var goblin_item_index := int(goblin_world.items_root.get_child(0).get_meta(ProcGenWorld.GENERATED_INDEX_META))
	GameSession.mark_procedural_enemy_cleared(1, goblin_enemy_index)
	GameSession.mark_procedural_item_picked_up(1, goblin_item_index)
	observed["goblin_boss_quest_ids"] = _active_boss_quest_ids()

	await _return_to_overworld_and_wait(goblin_world)
	observed["scene_paths"].append(get_tree().current_scene.scene_file_path)
	overworld = get_tree().current_scene as ProceduralOverworld
	await _activate_overworld_entrance_and_wait(overworld, ProceduralGameSession.SLIME_DUNGEON_ID)
	var slime_world := get_tree().current_scene as ProcGenWorld
	observed["scene_paths"].append(slime_world.scene_file_path)
	var slime_dungeon := GameSession.procedural_game_session.dungeon
	var slime_seed := GameSession.get_procedural_floor_config(1).seed_value
	var slime_enemy_index := int(slime_world.enemies_root.get_child(0).get_meta(ProcGenWorld.GENERATED_INDEX_META))
	var slime_item_index := int(slime_world.items_root.get_child(0).get_meta(ProcGenWorld.GENERATED_INDEX_META))
	GameSession.mark_procedural_enemy_cleared(1, slime_enemy_index)
	GameSession.mark_procedural_item_picked_up(1, slime_item_index)
	observed["slime_seed"] = slime_seed
	observed["slime_enemy_index"] = slime_enemy_index
	observed["slime_item_index"] = slime_item_index
	observed["slime_boss_quest_ids"] = _active_boss_quest_ids()
	observed["goblin_enemy_cleared"] = goblin_dungeon.is_enemy_cleared(1, goblin_enemy_index)
	observed["goblin_item_picked_up"] = goblin_dungeon.is_item_picked_up(1, goblin_item_index)

	await _return_to_overworld_and_wait(slime_world)
	observed["scene_paths"].append(get_tree().current_scene.scene_file_path)
	overworld = get_tree().current_scene as ProceduralOverworld
	await _activate_overworld_entrance_and_wait(overworld, ProceduralGameSession.GOBLIN_DUNGEON_ID)
	var revisited_goblin_world := get_tree().current_scene as ProcGenWorld
	observed["scene_paths"].append(revisited_goblin_world.scene_file_path)
	observed["revisited_goblin_seed"] = GameSession.get_procedural_floor_config(1).seed_value
	observed["revisited_boss_quest_ids"] = _active_boss_quest_ids()
	observed["revisited_goblin_enemy_present"] = _has_generated_index(
		revisited_goblin_world.enemies_root,
		goblin_enemy_index
	)
	observed["revisited_goblin_item_present"] = _has_generated_index(
		revisited_goblin_world.items_root,
		goblin_item_index
	)
	observed["slime_enemy_cleared"] = slime_dungeon.is_enemy_cleared(1, slime_enemy_index)
	observed["slime_item_picked_up"] = slime_dungeon.is_item_picked_up(1, slime_item_index)
	return observed


func _activate_overworld_entrance_and_wait(world: ProceduralOverworld, dungeon_id: String) -> void:
	var player: Node2D = world.get_node("Player")
	for entrance_id in [ProceduralGameSession.GOBLIN_DUNGEON_ID, ProceduralGameSession.SLIME_DUNGEON_ID]:
		world.get_dungeon_entrance(entrance_id).call("_on_body_exited", player)
	world.get_dungeon_entrance(dungeon_id).call("_on_body_entered", player)
	await wait_process_frames(2)


func _return_to_overworld_and_wait(world: ProcGenWorld) -> void:
	world.stairs_up.call("_on_body_exited", world.player)
	world.stairs_up.call("_on_body_entered", world.player)
	await wait_process_frames(2)


func _active_boss_quest_ids() -> Array[String]:
	var ids: Array[String] = []
	for quest in QuestLog.new().get_quests():
		if quest.achievement_id.begins_with("generated_boss_"):
			ids.append(quest.achievement_id)
	ids.sort()
	return ids


func _has_generated_index(root: Node, generated_index: int) -> bool:
	for content in root.get_children():
		if (
			content.has_meta(ProcGenWorld.GENERATED_INDEX_META)
			and int(content.get_meta(ProcGenWorld.GENERATED_INDEX_META)) == generated_index
		):
			return true
	return false
