class_name ProcGenWorld
extends WorldLevel


@export var seed_value: int = 0


const PROCEDURAL_WORLD_SCENE_PATH := "res://procedural/proc_gen_world.tscn"
const START_MENU_SCENE_PATH := "res://gui/start_gui.tscn"
const STAIRS_UP_SCENE: PackedScene = preload("res://procedural/stairs_up.tscn")
const STAIRS_DOWN_SCENE: PackedScene = preload("res://procedural/stairs_down.tscn")

const DUNGEON_ATLAS_ID: int = 1
const STONE_TERRAIN_ID: int = 0
const SAND_TERRAIN_ID: int = 1
const DIRT_TERRAIN_ID: int = 2
const HARDER_DUNGEON_START_LEVEL: int = 4
const TILE_SIZE: int = 16
const GENERATED_INDEX_META := "generated_index"
@warning_ignore("integer_division")
const TILE_SIZE_HALF: Vector2 = Vector2(TILE_SIZE / 2, TILE_SIZE / 2)

var floor_generator: DungeonFloorGenerator = DungeonFloorGenerator.new()
var dungeon_floor: DungeonFloor
var stairs_up: ProceduralStairs
var stairs_down: ProceduralStairs
var _clear_bonus: int = 0

@onready var locations_root: Node2D = $Locations


func _ready() -> void:
	var level_config := _resolve_level_config()
	if level_config == null:
		return
	generate_world(level_config)
	super._ready()


func _get_world_title() -> String:
	return "Ebene %d" % GameSession.get_procedural_level()


func _resolve_level_config() -> FloorConfig:
	var level_config := GameSession.get_procedural_floor_config(GameSession.get_procedural_level())
	if level_config == null:
		return null
	if seed_value != GameSession.NO_SEED:
		level_config.seed_value = seed_value
	return level_config


func generate_world(level_config: FloorConfig) -> void:
	seed_value = level_config.seed_value
	_clear_bonus = GameSession.get_procedural_clear_bonus(level_config.splits)
	dungeon_floor = floor_generator.generate_floor(level_config, GameSession.procedural_game_session.dungeon.get_boss_catalog())
	GameSession.procedural_game_session.dungeon.record_floor_enemy_count(level_config.level, dungeon_floor.enemies.size())
	dungeon_floor.id = "dungeon_procedural"
	_place_dungeon(dungeon_floor)
	_place_stairs(dungeon_floor)
	_place_player()
	_place_enemies(dungeon_floor)
	_place_items(dungeon_floor)


func _setup_locations() -> void:
	super._setup_locations()
	AchievementManager.register_location_bonus(dungeon_floor.id, _clear_bonus)


func _place_dungeon(generated_dungeon: DungeonFloor) -> void:
	var floor_terrain_id := SAND_TERRAIN_ID
	if GameSession.get_procedural_level() >= HARDER_DUNGEON_START_LEVEL:
		floor_terrain_id = DIRT_TERRAIN_ID
	tile_map_layer.set_cells_terrain_connect(generated_dungeon.wall_arr, DUNGEON_ATLAS_ID, STONE_TERRAIN_ID)
	tile_map_layer.set_cells_terrain_connect(generated_dungeon.floor_arr, DUNGEON_ATLAS_ID, floor_terrain_id)


func _place_stairs(generated_dungeon: DungeonFloor) -> void:
	stairs_up = _add_stairs(STAIRS_UP_SCENE, generated_dungeon.stairs_up_position)
	stairs_down = null
	if generated_dungeon.has_stairs_down():
		stairs_down = _add_stairs(STAIRS_DOWN_SCENE, generated_dungeon.stairs_down_position)


func _add_stairs(stairs_scene: PackedScene, tile_position: Vector2i) -> ProceduralStairs:
	var stairs := stairs_scene.instantiate() as ProceduralStairs
	stairs.position = locations_root.to_local(tile_map_layer.to_global(tile_map_layer.map_to_local(tile_position)))
	stairs.activated.connect(_on_stairs_activated)
	locations_root.add_child(stairs)
	return stairs


func _place_player() -> void:
	var spawn_stairs := stairs_up
	if GameSession.is_procedural_spawn_at_end() and stairs_down != null:
		spawn_stairs = stairs_down
	spawn_stairs.place_player(player)


func _place_enemies(generated_dungeon: DungeonFloor) -> void:
	var level_index := GameSession.get_procedural_level()
	for index in generated_dungeon.enemies.size():
		var enemy := generated_dungeon.enemies[index]
		if enemy.stats.category == EnemyStats.Category.BOSS:
			AchievementManager.link_generated_boss(level_index, enemy)
		if GameSession.is_procedural_enemy_cleared(level_index, index):
			enemy.free()
			continue
		enemy.set_meta(GENERATED_INDEX_META, index)
		enemy.location = generated_dungeon.id
		enemy.position = _world_position(enemy.position)
		enemy.defeated.connect(_on_generated_enemy_defeated)
		enemies_root.add_child(enemy)


func _place_items(generated_dungeon: DungeonFloor) -> void:
	var level_index := GameSession.get_procedural_level()
	for index in generated_dungeon.items.size():
		var item := generated_dungeon.items[index]
		if GameSession.is_procedural_item_picked_up(level_index, index):
			item.free()
			continue
		item.set_meta(GENERATED_INDEX_META, index)
		item.position = _world_position(item.position)
		items_root.add_child(item)


func _on_generated_enemy_defeated(enemy: Enemy) -> void:
	if enemy.has_meta(GENERATED_INDEX_META):
		GameSession.mark_procedural_enemy_cleared(GameSession.get_procedural_level(), enemy.get_meta(GENERATED_INDEX_META))


func _on_item_picked_up(item: ItemScene) -> void:
	super._on_item_picked_up(item)
	if item.has_meta(GENERATED_INDEX_META) and item.is_queued_for_deletion():
		GameSession.mark_procedural_item_picked_up(GameSession.get_procedural_level(), item.get_meta(GENERATED_INDEX_META))


func _world_position(local_position: Vector2) -> Vector2:
	return local_position * TILE_SIZE + TILE_SIZE_HALF


func _resolve_seed() -> int:
	var level_config := GameSession.get_procedural_floor_config(GameSession.get_procedural_level())
	if level_config == null:
		return GameSession.NO_SEED
	if seed_value != GameSession.NO_SEED:
		return seed_value
	return level_config.seed_value


func get_start_position() -> Vector2:
	return player.global_position


func _on_stairs_activated(goes_down: bool) -> void:
	var previous_level := GameSession.get_procedural_level()
	if _handle_stair_transition(goes_down):
		_leave_dungeon()
		return
	if GameSession.get_procedural_level() == previous_level:
		return
	get_tree().call_deferred("change_scene_to_file", PROCEDURAL_WORLD_SCENE_PATH)


func _handle_stair_transition(goes_down: bool) -> bool:
	var current_level := GameSession.get_procedural_level()
	if GameSession.get_procedural_floor_config(current_level) == null:
		return false
	if goes_down:
		var next_level_index := current_level + 1
		var next_level_config := GameSession.get_procedural_floor_config(next_level_index)
		if next_level_config == null:
			return false
		GameSession.set_procedural_level(next_level_index)
		GameSession.set_procedural_spawn_at_end(false)
		return false

	if GameSession.get_procedural_level() == ProceduralGameSession.FIRST_PROCEDURAL_LEVEL:
		return true

	GameSession.set_procedural_level(GameSession.get_procedural_level() - 1)
	GameSession.set_procedural_spawn_at_end(true)
	return false


func _leave_dungeon() -> void:
	GameSession.display_state = GameSession.DisplayState.NONE
	GameSession.stop_run()
	var has_highscore := HighscoreManager.is_highscore(GameSession.score)
	var destination := _resolve_procedural_run_end_scene(has_highscore)
	get_tree().call_deferred("change_scene_to_file", destination)


func _resolve_procedural_run_end_scene(has_highscore: bool) -> String:
	if has_highscore:
		return NAME_ENTRY_DIALOG_PATH
	return START_MENU_SCENE_PATH
