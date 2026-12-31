extends GutTest


const PROCEDURAL_OVERWORLD_SCENE = preload("res://world/overworld.tscn")
const DUNGEON_ENTRANCE_SCENE = preload("res://locations/dungeon_entrance.tscn")
const TRANSIENT_SCENE_PATHS := [
	"res://world/proc_gen_world.tscn",
	"res://world/overworld.tscn",
	"res://gui/start_gui.tscn",
	"res://gui/name_entry_dialog.tscn",
	"res://gui/highscore_gui.tscn"
]

var original_dungeons: Array[Dungeon]
var original_dungeon: Dungeon
var original_level: int
var original_spawn_at_end: bool
var original_generator: DungeonGenerator
var original_character: Character
var original_character_hit_points: int
var original_score: int
var original_world_seed: int


func before_each() -> void:
	original_dungeons.assign(GameSession.dungeons)
	original_dungeon = GameSession.dungeon
	original_level = GameSession.procedural_level
	original_spawn_at_end = GameSession.procedural_spawn_at_end
	original_generator = GameSession.dungeon_generator
	original_character = CharacterManager.current
	original_character_hit_points = original_character.hit_points
	original_score = GameSession.score
	original_world_seed = GameSession.world_seed
	GameSession.reset_procedural_progression()
	get_tree().paused = false
	GameSession.display_state = GameSession.DisplayState.NONE
	GameSession.score = 0
	GameSession.world_seed = 3


func after_each() -> void:
	get_tree().paused = false
	var current_scene := get_tree().current_scene
	if current_scene != null and current_scene.scene_file_path in TRANSIENT_SCENE_PATHS:
		current_scene.queue_free()
		await wait_process_frames(1)
	GameSession.reset_procedural_progression()
	GameSession.dungeons.assign(original_dungeons)
	GameSession.dungeon = original_dungeon
	GameSession.procedural_level = original_level
	GameSession.procedural_spawn_at_end = original_spawn_at_end
	GameSession.dungeon_generator = original_generator
	GameSession.display_state = GameSession.DisplayState.NONE
	GameSession.score = original_score
	GameSession.world_seed = original_world_seed
	CharacterManager.current = original_character
	original_character.hit_points = original_character_hit_points
	AchievementManager.reset()


func test_overworld_has_dynamic_labeled_entrances_for_each_dungeon():
	# arrange
	GameSession.world_seed = 3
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


func test_overworld_scene_has_no_prepared_entrances():
	# arrange
	var world: Overworld = autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())

	# act
	var locations := world.get_node("Locations")

	# assert
	assert_eq(locations.get_child_count(), 0)


func test_overworld_recreates_placement_for_the_same_seed():
	# arrange
	var first: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	var expected_start := first.player.global_position
	var expected_goblin := first.get_dungeon_entrance(GameSession.GOBLIN_DUNGEON_ID).global_position
	var expected_slime := first.get_dungeon_entrance(GameSession.SLIME_DUNGEON_ID).global_position

	# act
	var second: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())

	# assert
	assert_eq(second.player.global_position, expected_start)
	assert_eq(second.get_dungeon_entrance(GameSession.GOBLIN_DUNGEON_ID).global_position, expected_goblin)
	assert_eq(second.get_dungeon_entrance(GameSession.SLIME_DUNGEON_ID).global_position, expected_slime)


func test_overworld_places_entrances_on_nearest_biome_cells():
	# arrange
	GameSession.world_seed = 3
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())

	# act
	var start := world.tile_map_layer.local_to_map(world.tile_map_layer.to_local(world.player.global_position))

	# assert
	assert_true(start in world.grass_arr)
	var previous_entrances: Array[Vector2i] = []
	for pair in [
		[GameSession.GOBLIN_DUNGEON_ID, world.mountains_arr],
		[GameSession.SLIME_DUNGEON_ID, world.hills_arr],
	]:
		var entrance := world.get_dungeon_entrance(pair[0])
		assert_not_null(entrance)
		if entrance == null:
			continue
		var actual := world.tile_map_layer.local_to_map(world.tile_map_layer.to_local(entrance.global_position))
		assert_true(actual in pair[1])
		var actual_distance := absi(actual.x - start.x) + absi(actual.y - start.y)
		assert_gte(actual_distance, 5)
		for previous in previous_entrances:
			assert_gte(absi(actual.x - previous.x) + absi(actual.y - previous.y), 5)
		for cell: Vector2i in pair[1]:
			var distance := absi(cell.x - start.x) + absi(cell.y - start.y)
			var eligible := distance >= 5
			for previous in previous_entrances:
				if absi(cell.x - previous.x) + absi(cell.y - previous.y) < 5:
					eligible = false
			if eligible:
				assert_gte(distance, actual_distance)
		previous_entrances.append(actual)


func test_overworld_entrance_uses_inclusive_manhattan_distance():
	# arrange
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	world._clear_generated_entrances()
	await wait_process_frames(1)
	world.starting_position = Vector2i(6, 6)
	var cells: Array[Vector2i] = [Vector2i(10, 6), Vector2i(9, 8), Vector2i(12, 6)]

	# act
	world._create_dungeon_entrance("test", "Test", cells)

	# assert
	var entrance := world.get_dungeon_entrance("test")
	assert_not_null(entrance)
	if entrance != null:
		assert_eq(world.tile_map_layer.local_to_map(world.tile_map_layer.to_local(entrance.global_position)), cells[1])


func test_overworld_nearest_entrance_ties_use_first_cell():
	# arrange
	GameSession.world_seed = 3
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	world._clear_generated_entrances()
	await wait_process_frames(1)
	world.starting_position = Vector2i(6, 6)
	var cells: Array[Vector2i] = [Vector2i(11, 6), Vector2i(1, 6), Vector2i(6, 12)]

	# act
	world._create_dungeon_entrance("test", "Test", cells)

	# assert
	var entrance := world.get_dungeon_entrance("test")
	assert_not_null(entrance)
	if entrance != null:
		assert_eq(world.tile_map_layer.local_to_map(world.tile_map_layer.to_local(entrance.global_position)), cells[0])


func test_overworld_entrances_use_inclusive_distance_from_previous_entrance():
	# arrange
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	world._clear_generated_entrances()
	await wait_process_frames(1)
	world.grass_arr.assign([Vector2i(10, 10)])
	world.mountains_arr.assign([Vector2i(15, 10)])
	world.hills_arr.assign([Vector2i(19, 10), Vector2i(15, 15), Vector2i(16, 15)])

	# act
	world._place_overworld_entities(3)

	# assert
	var goblin := world.get_dungeon_entrance(GameSession.GOBLIN_DUNGEON_ID)
	var slime := world.get_dungeon_entrance(GameSession.SLIME_DUNGEON_ID)
	assert_not_null(goblin)
	assert_not_null(slime)
	if goblin != null and slime != null:
		assert_eq(world.tile_map_layer.local_to_map(world.tile_map_layer.to_local(goblin.global_position)), Vector2i(15, 10))
		assert_eq(world.tile_map_layer.local_to_map(world.tile_map_layer.to_local(slime.global_position)), Vector2i(15, 15))


func test_overworld_omits_entrance_too_close_to_previous_entrance():
	# arrange
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	world._clear_generated_entrances()
	await wait_process_frames(1)
	world.grass_arr.assign([Vector2i(10, 10)])
	world.mountains_arr.assign([Vector2i(15, 10)])
	world.hills_arr.assign([Vector2i(19, 10)])

	# act
	world._place_overworld_entities(3)

	# assert
	assert_push_warning("Cannot place dungeon entrance 'slime'")
	assert_not_null(world.get_dungeon_entrance(GameSession.GOBLIN_DUNGEON_ID))
	assert_null(world.get_dungeon_entrance(GameSession.SLIME_DUNGEON_ID))


func test_overworld_omits_only_dungeon_without_eligible_cells(parameters = use_parameters([
	[GameSession.GOBLIN_DUNGEON_ID, false],
	[GameSession.GOBLIN_DUNGEON_ID, true],
	[GameSession.SLIME_DUNGEON_ID, false],
	[GameSession.SLIME_DUNGEON_ID, true],
])):
	# arrange
	var unavailable_id: String = parameters[0]
	var empty_terrain: bool = parameters[1]
	var available_id := GameSession.SLIME_DUNGEON_ID if unavailable_id == GameSession.GOBLIN_DUNGEON_ID else GameSession.GOBLIN_DUNGEON_ID
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	world._clear_generated_entrances()
	await wait_process_frames(1)
	world.grass_arr.assign([Vector2i(10, 10)])
	var unavailable_cells: Array[Vector2i] = []
	if not empty_terrain:
		unavailable_cells.assign([Vector2i(14, 10), Vector2i(12, 12)])
	var available_cells: Array[Vector2i] = [Vector2i(13, 12)]
	world.mountains_arr.assign(unavailable_cells if unavailable_id == GameSession.GOBLIN_DUNGEON_ID else available_cells)
	world.hills_arr.assign(unavailable_cells if unavailable_id == GameSession.SLIME_DUNGEON_ID else available_cells)

	# act
	world._place_overworld_entities(3)

	# assert
	assert_push_warning("Cannot place dungeon entrance '%s'" % unavailable_id)
	assert_null(world.get_dungeon_entrance(unavailable_id))
	var entrance := world.get_dungeon_entrance(available_id)
	assert_not_null(entrance)
	if entrance != null:
		assert_eq(world.tile_map_layer.local_to_map(world.tile_map_layer.to_local(entrance.global_position)), available_cells[0])


func test_overworld_without_grass_returns_to_start_menu():
	# arrange
	var world: Overworld = PROCEDURAL_OVERWORLD_SCENE.instantiate()
	world.width = 0
	world.height = 1

	# act
	add_child_autofree(world)

	# assert
	assert_push_error("Cannot place the player: overworld has no grass cells.")
	assert_eq(world.locations_root.get_child_count(), 0)
	await wait_process_frames(2)
	assert_eq(get_tree().current_scene.scene_file_path, "res://gui/start_gui.tscn")


func test_overworld_without_grass_on_regeneration_returns_to_start_menu():
	# arrange
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	world.grass_arr.clear()

	# act
	world._place_overworld_entities(3)

	# assert
	assert_push_error("Cannot place the player: overworld has no grass cells.")
	assert_eq(world.locations_root.get_child_count(), 0)
	await wait_process_frames(2)
	assert_eq(get_tree().current_scene.scene_file_path, "res://gui/start_gui.tscn")


func test_overworld_without_active_dungeon_entrance_returns_to_start_menu():
	# arrange
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(GameSession.GOBLIN_DUNGEON_ID)
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	world.mountains_arr.clear()

	# act
	world._place_overworld_entities(3)

	# assert
	assert_push_warning("Cannot place dungeon entrance 'goblin'")
	assert_push_error("No overworld entrance exists for dungeon 'goblin'.")
	await wait_process_frames(2)
	assert_eq(get_tree().current_scene.scene_file_path, "res://gui/start_gui.tscn")


func test_overworld_terrain_fills_configured_bounds():
	# arrange
	var world: Overworld = PROCEDURAL_OVERWORLD_SCENE.instantiate()
	world.width = 20
	world.height = 14
	add_child_autofree(world)

	# act
	var used_rect := world.tile_map_layer.get_used_rect()

	# assert
	assert_push_error("Cannot place the player: overworld has no grass cells.")
	assert_eq(used_rect, Rect2i(0, 0, 20, 14))
	assert_eq(world.tile_map_layer.get_used_cells().size(), 20 * 14)


func test_overworld_terrain_repeats_biome_layout_for_same_seed():
	# arrange
	var world: Overworld = PROCEDURAL_OVERWORLD_SCENE.instantiate()
	world.width = 32
	world.height = 24
	add_child_autofree(world)
	world._generate_overworld_terrain(4711)
	var expected := _terrain_layout(world.tile_map_layer, world.width, world.height)
	world.tile_map_layer.clear()

	# act
	world._generate_overworld_terrain(4711)

	# assert
	assert_eq(_terrain_layout(world.tile_map_layer, world.width, world.height), expected)


func test_overworld_terrain_arrays_are_cleared_on_regeneration():
	# arrange
	var world: Overworld = PROCEDURAL_OVERWORLD_SCENE.instantiate()
	world.width = 20
	world.height = 14
	add_child_autofree(world)
	world.width = 8
	world.height = 6
	var noise: Noise = world.noise_texture.noise.duplicate()
	noise.seed = 4711
	var expected := {
		Overworld.WATER_TERRAIN_ID: [],
		Overworld.GRASS_TERRAIN_ID: [],
		Overworld.HILLS_TERRAIN_ID: [],
		Overworld.MOUNTAINS_TERRAIN_ID: [],
	}
	for x in range(world.width):
		for y in range(world.height):
			var terrain := world._terrain_for_noise(noise.get_noise_2d(x, y))
			expected[terrain].append(Vector2i(x, y))

	# act
	world._generate_overworld_terrain(4711)

	# assert
	assert_push_error_count(2)
	assert_eq(world.water_arr, expected[Overworld.WATER_TERRAIN_ID])
	assert_eq(world.grass_arr, expected[Overworld.GRASS_TERRAIN_ID])
	assert_eq(world.hills_arr, expected[Overworld.HILLS_TERRAIN_ID])
	assert_eq(world.mountains_arr, expected[Overworld.MOUNTAINS_TERRAIN_ID])
	assert_eq(world.water_arr.size() + world.grass_arr.size() + world.hills_arr.size() + world.mountains_arr.size(), 8 * 6)


func test_overworld_terrain_threshold_boundaries(parameters = use_parameters([
	[-0.001, Overworld.WATER_TERRAIN_ID],
	[0.0, Overworld.WATER_TERRAIN_ID],
	[0.001, Overworld.GRASS_TERRAIN_ID],
	[0.2, Overworld.GRASS_TERRAIN_ID],
	[0.201, Overworld.HILLS_TERRAIN_ID],
	[0.4, Overworld.HILLS_TERRAIN_ID],
	[0.401, Overworld.MOUNTAINS_TERRAIN_ID],
])):
	# arrange
	var noise_value: float = parameters[0]
	var world: Overworld = autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())

	# act
	var terrain := world._terrain_for_noise(noise_value)

	# assert
	assert_eq(terrain, parameters[1])


func test_overworld_terrain_arrays_contain_one_cell_per_overworld_cell():
	# arrange
	var world: Overworld = autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	var noise := FastNoiseLite.new()
	noise.seed = 4711

	# act
	world._classify_terrain_cells(noise)

	# assert
	var cell_count := 0
	for cells in [world.water_arr, world.grass_arr, world.hills_arr, world.mountains_arr]:
		cell_count += cells.size()

	assert_eq(cell_count, world.width * world.height)


func test_overworld_terrain_arrays_partition_configured_bounds():
	# arrange
	var world: Overworld = autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	world.width = 32
	world.height = 24
	var noise := FastNoiseLite.new()
	noise.seed = 4711
	noise.frequency = 0.1

	# act
	world._classify_terrain_cells(noise)

	# assert
	var seen := {}
	var incorrect: Array[Vector2i] = []
	for terrain in [
		[Overworld.WATER_TERRAIN_ID, world.water_arr],
		[Overworld.GRASS_TERRAIN_ID, world.grass_arr],
		[Overworld.HILLS_TERRAIN_ID, world.hills_arr],
		[Overworld.MOUNTAINS_TERRAIN_ID, world.mountains_arr],
	]:
		var terrain_id: int = terrain[0]
		for position: Vector2i in terrain[1]:
			if seen.has(position) or position.x < 0 or position.x >= world.width or position.y < 0 or position.y >= world.height:
				incorrect.append(position)
			seen[position] = terrain_id
			var value := noise.get_noise_2d(position.x, position.y)
			if terrain_id != world._terrain_for_noise(value):
				incorrect.append(position)
	assert_true(incorrect.is_empty(), "Each position must occur once in its noise biome: %s" % [incorrect])
	assert_eq(seen.size(), world.width * world.height)


func test_overworld_terrain_tiles_match_noise_biomes(parameters = use_parameters([
	[4711],
	[1234],
])):
	# arrange
	GameSession.world_seed = parameters[0]
	var world: Overworld = PROCEDURAL_OVERWORLD_SCENE.instantiate()
	add_child_autofree(world)

	# act
	var layout := _terrain_layout(world.tile_map_layer, world.width, world.height)

	# assert
	var mismatches: Array[Vector2i] = []
	var index := 0
	for x in range(world.width):
		for y in range(world.height):
			var expected := world._terrain_for_noise(world.noise_texture.noise.get_noise_2d(x, y))
			if layout[index] != expected:
				mismatches.append(Vector2i(x, y))
			index += 1
	assert_true(mismatches.is_empty(), "Rendered terrain must match its biome: %s" % [mismatches])


func test_overworld_borders_and_camera_follow_generated_bounds():
	# arrange
	var world: Overworld = PROCEDURAL_OVERWORLD_SCENE.instantiate()
	world.width = 40
	world.height = 32

	# act
	add_child_autofree(world)

	# assert
	var camera: Camera2D = world.player.camera_2d
	assert_eq(camera.limit_left, 0)
	assert_eq(camera.limit_top, 0)
	assert_eq(camera.limit_right, 40 * Overworld.TILE_SIZE)
	assert_eq(camera.limit_bottom, 32 * Overworld.TILE_SIZE)
	assert_eq(world.map_borders.north_border.position, Vector2.ZERO)
	assert_eq(world.map_borders.west_border.position, Vector2.ZERO)
	assert_eq(world.map_borders.east_border.position, Vector2(40 * Overworld.TILE_SIZE, 0))
	assert_eq(world.map_borders.south_border.position, Vector2(0, 32 * Overworld.TILE_SIZE))


func test_player_can_move_on_generated_overworld():
	# arrange
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	var initial_position := world.player.global_position
	Input.action_press("move_right")

	# act
	await wait_physics_frames(4)

	# assert
	Input.action_release("move_right")
	assert_gt(world.player.global_position.x, initial_position.x)


func _terrain_layout(layer: TileMapLayer, width: int, height: int) -> Array[int]:
	var result: Array[int] = []
	for x in range(width):
		for y in range(height):
			var data := layer.get_cell_tile_data(Vector2i(x, y))
			result.append(data.terrain if data != null else -1)
	return result


func test_dungeon_entrance_emits_its_identity_for_the_player():
	# arrange
	var entrance := _create_entrance("slime")
	var player: Player = autofree(Player.new())
	player.name = "Player"
	var entered_ids: Array[String] = []
	entrance.connect("dungeon_entered", func(dungeon_id: String): entered_ids.append(dungeon_id))

	# act
	entrance.call("_on_body_entered", player)

	# assert
	assert_eq(entered_ids, ["slime"])


func test_dungeon_entrance_ignores_non_player_named_player():
	# arrange
	var entrance := _create_entrance("slime")
	var player: Node2D = autofree(Node2D.new())
	player.name = "Player"
	var real_player: Player = autofree(Player.new())
	entrance.call("place_player", real_player)
	watch_signals(entrance)

	# act
	entrance.call("_on_body_exited", player)
	entrance.call("_on_body_entered", player)

	# assert
	assert_signal_not_emitted(entrance, "dungeon_entered")
	assert_true(entrance.get("_ignore_player_until_exit"))


func test_each_entrance_selects_and_loads_its_matching_dungeon(parameters = use_parameters([
	[GameSession.GOBLIN_DUNGEON_ID],
	[GameSession.SLIME_DUNGEON_ID]
])):
	# arrange
	var dungeon_id: String = parameters[0]
	GameSession.start_procedural_run()
	var world = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	var entrance: Area2D = world.call("get_dungeon_entrance", dungeon_id) as Area2D
	var player: Player = autofree(Player.new())
	player.name = "Player"

	# act
	await _activate_entrance_and_wait(entrance, player)

	# assert
	assert_eq(get_tree().current_scene.scene_file_path, "res://world/proc_gen_world.tscn")
	assert_eq(GameSession.dungeon.dungeon_id, dungeon_id)
	assert_eq(GameSession.get_procedural_level(), GameSession.FIRST_PROCEDURAL_LEVEL)


func test_active_dungeon_arrival_spawns_at_its_entrance(parameters = use_parameters([
	[GameSession.GOBLIN_DUNGEON_ID],
	[GameSession.SLIME_DUNGEON_ID]
])):
	# arrange
	var dungeon_id: String = parameters[0]
	GameSession.start_procedural_run()
	var initial: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())
	var initial_start := initial.starting_position
	var expected_position := initial.get_dungeon_entrance(dungeon_id).global_position
	GameSession.select_procedural_dungeon(dungeon_id)

	# act
	var world: Overworld = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())

	# assert
	var arrival: Area2D = world.call("get_dungeon_entrance", dungeon_id) as Area2D
	var player: Node2D = world.get_node("Player") as Node2D
	assert_eq(world.starting_position, initial_start)
	assert_eq(arrival.global_position, expected_position)
	assert_eq(player.global_position, arrival.global_position)
	assert_true(arrival.get("_ignore_player_until_exit"))


func test_overworld_shows_player_and_pause_ui_without_a_timer():
	# arrange
	var world = add_child_autofree(PROCEDURAL_OVERWORLD_SCENE.instantiate())

	# act
	var ui: CanvasLayer = world.get_node("UI")

	# assert
	assert_not_null(ui.get_node("PlayerStatsSheet"))
	assert_not_null(ui.get_node("PauseGui/PauseMenu"))
	assert_null(ui.get_node_or_null("CountdownTimerWidget"))


func test_pause_menu_ends_the_run_through_the_existing_route():
	# arrange
	GameSession.start_procedural_run()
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


func test_goblin_to_slime_to_goblin_round_trip_preserves_run_state():
	# arrange
	seed(4711)
	original_character.hit_points = original_character.max_hit_points - 1
	GameSession.score = 1234
	GameSession.start_procedural_run()

	# act
	var round_trip: Dictionary = await _perform_goblin_slime_goblin_round_trip()

	# assert
	assert_eq(
		round_trip["scene_paths"],
		[
			"res://world/proc_gen_world.tscn",
			"res://world/overworld.tscn",
			"res://world/proc_gen_world.tscn",
			"res://world/overworld.tscn",
			"res://world/proc_gen_world.tscn"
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
	assert_eq(GameSession.dungeon.dungeon_id, GameSession.GOBLIN_DUNGEON_ID)
	assert_same(CharacterManager.current, original_character)
	assert_eq(CharacterManager.current.hit_points, original_character.max_hit_points - 1)
	assert_eq(GameSession.score, 1234)
	assert_eq(GameSession.dungeons[1].is_enemy_cleared(1, round_trip["slime_enemy_index"]), true)
	assert_eq(GameSession.dungeons[1].is_item_picked_up(1, round_trip["slime_item_index"]), true)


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
	assert_signal_not_emitted(entrance, "dungeon_entered")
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
	assert_signal_emitted_with_parameters(entrance, "dungeon_entered", ["goblin"])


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


func _perform_goblin_slime_goblin_round_trip() -> Dictionary:
	var observed := {
		"scene_paths": []
	}
	await _load_overworld_as_current_scene()
	var overworld := get_tree().current_scene as Overworld
	await _activate_overworld_entrance_and_wait(overworld, GameSession.GOBLIN_DUNGEON_ID)
	var goblin_world := get_tree().current_scene as ProcGenWorld
	observed["scene_paths"].append(goblin_world.scene_file_path)
	observed["goblin_seed"] = GameSession.get_procedural_floor_config(1).seed_value
	var goblin_dungeon := GameSession.dungeon
	var goblin_enemy_index := int(goblin_world.enemies_root.get_child(0).get_meta(ProcGenWorld.GENERATED_INDEX_META))
	var goblin_item_index := int(goblin_world.items_root.get_child(0).get_meta(ProcGenWorld.GENERATED_INDEX_META))
	GameSession.mark_procedural_enemy_cleared(1, goblin_enemy_index)
	GameSession.mark_procedural_item_picked_up(1, goblin_item_index)
	observed["goblin_boss_quest_ids"] = _active_boss_quest_ids()

	await _return_to_overworld_and_wait(goblin_world)
	observed["scene_paths"].append(get_tree().current_scene.scene_file_path)
	overworld = get_tree().current_scene as Overworld
	await _activate_overworld_entrance_and_wait(overworld, GameSession.SLIME_DUNGEON_ID)
	var slime_world := get_tree().current_scene as ProcGenWorld
	observed["scene_paths"].append(slime_world.scene_file_path)
	var slime_dungeon := GameSession.dungeon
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
	overworld = get_tree().current_scene as Overworld
	await _activate_overworld_entrance_and_wait(overworld, GameSession.GOBLIN_DUNGEON_ID)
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


func _activate_overworld_entrance_and_wait(world: Overworld, dungeon_id: String) -> void:
	var player: Node2D = world.get_node("Player")
	for entrance_id in [GameSession.GOBLIN_DUNGEON_ID, GameSession.SLIME_DUNGEON_ID]:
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
