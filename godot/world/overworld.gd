class_name Overworld
extends WorldLevel


const PROCEDURAL_WORLD_SCENE := "res://world/proc_gen_world.tscn"
const START_MENU_SCENE := "res://gui/start_gui.tscn"
const DUNGEON_ENTRANCE_SCENE := preload("res://locations/dungeon_entrance.tscn")
const TILE_SIZE: int = 16
const MIN_DUNGEON_ENTRANCE_DISTANCE: int = 5

const OVERWORLD_TILESET_ID: int = 0

const WATER_LEVEL: float = 0.0
const GRASS_LEVEL: float = 0.2
const HILLS_LEVEL: float = 0.4
const MOUNTAINS_LEVEL: float = 0.6

const WATER_TERRAIN_ID: int = 1
const GRASS_TERRAIN_ID: int = 0
const HILLS_TERRAIN_ID: int = 3
const MOUNTAINS_TERRAIN_ID: int = 4

const WATER_TILE := Vector2i(10, 1)

@export var noise_texture: NoiseTexture2D
@export var width: int = 64
@export var height: int = 48

var water_arr: Array[Vector2i] = []
var grass_arr: Array[Vector2i] = []
var hills_arr: Array[Vector2i] = []
var mountains_arr: Array[Vector2i] = []
var starting_position: Vector2i
var _generated_entrances: Array[DungeonEntrance] = []

@onready var locations_root: Node2D = $Locations


func _ready() -> void:
	var seed_value = GameSession.get_or_create_world_seed()
	_generate_overworld_terrain(seed_value)
	super._ready()


func get_dungeon_entrance(dungeon_id: String) -> Area2D:
	for child in locations_root.get_children():
		if child is DungeonEntrance and child.dungeon_id == dungeon_id:
			return child as Area2D
	return null


func _generate_overworld_terrain(seed_value: int) -> void:
	var noise: Noise = noise_texture.noise
	noise.seed = seed_value
	_classify_terrain_cells(noise)
	_place_terrain()
	if is_node_ready():
		_setup_limits_and_borders()
	_place_overworld_entities(seed_value)


func _classify_terrain_cells(noise: Noise) -> void:
	water_arr.clear()
	grass_arr.clear()
	hills_arr.clear()
	mountains_arr.clear()

	for x in range(width):
		for y in range(height):
			var noise_val: float = noise.get_noise_2d(x, y)
			var tile_pos: Vector2i = Vector2i(x, y)
			match _terrain_for_noise(noise_val):
				MOUNTAINS_TERRAIN_ID:
					mountains_arr.append(tile_pos)
				HILLS_TERRAIN_ID:
					hills_arr.append(tile_pos)
				GRASS_TERRAIN_ID:
					grass_arr.append(tile_pos)
				WATER_TERRAIN_ID:
					water_arr.append(tile_pos)


func _terrain_for_noise(noise_val: float) -> int:
	if noise_val > HILLS_LEVEL:
		return MOUNTAINS_TERRAIN_ID
	if noise_val > GRASS_LEVEL:
		return HILLS_TERRAIN_ID
	if noise_val > WATER_LEVEL:
		return GRASS_TERRAIN_ID
	return WATER_TERRAIN_ID


func _place_terrain() -> void:
	tile_map_layer.clear()
	for x in range(width):
		for y in range(height):
			tile_map_layer.set_cell(Vector2i(x, y), OVERWORLD_TILESET_ID, WATER_TILE)
	tile_map_layer.set_cells_terrain_connect(grass_arr, OVERWORLD_TILESET_ID, GRASS_TERRAIN_ID)
	tile_map_layer.set_cells_terrain_connect(hills_arr, OVERWORLD_TILESET_ID, HILLS_TERRAIN_ID)
	tile_map_layer.set_cells_terrain_connect(mountains_arr, OVERWORLD_TILESET_ID, MOUNTAINS_TERRAIN_ID)


func _place_overworld_entities(seed_value: int) -> void:
	_clear_generated_entrances()

	if _is_player_unplaceable():
		_handle_unplaceable_player()
		return

	starting_position = _select_starting_position(seed_value)
	_create_dungeon_entrance(GameSession.GOBLIN_DUNGEON_ID, "Goblin-Höhle", mountains_arr)
	_create_dungeon_entrance(GameSession.SLIME_DUNGEON_ID, "Schleim-Höhle", hills_arr)
	_place_player()


func _select_starting_position(seed_value: int) -> Vector2i:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return grass_arr[rng.randi_range(0, grass_arr.size() - 1)]


func _is_player_unplaceable() -> bool:
	return grass_arr.is_empty()


func _handle_unplaceable_player() -> void:
	push_error("Cannot place the player: overworld has no grass cells.")
	get_tree().call_deferred("change_scene_to_file", START_MENU_SCENE)


func _clear_generated_entrances() -> void:
	for entrance in _generated_entrances:
		locations_root.remove_child(entrance)
		entrance.queue_free()
	_generated_entrances.clear()


func _create_dungeon_entrance(dungeon_id: String, entrance_label: String, cells: Array[Vector2i]) -> void:
	var reference_cells := _get_entrance_reference_cells()
	var eligible_cells := _find_eligible_entrance_cells(cells, reference_cells)
	if eligible_cells.is_empty():
		push_warning("Cannot place dungeon entrance '%s': no eligible terrain cells at least %d tiles from the start and existing entrances." % [dungeon_id, MIN_DUNGEON_ENTRANCE_DISTANCE])
		return
	var closest := _find_closest_cell(eligible_cells)
	var entrance := _instantiate_dungeon_entrance(dungeon_id, entrance_label, closest)
	locations_root.add_child(entrance)
	_generated_entrances.append(entrance)


func _find_eligible_entrance_cells(cells: Array[Vector2i], reference_cells: Array[Vector2i]) -> Array[Vector2i]:
	var eligible_cells: Array[Vector2i] = []
	for cell in cells:
		var eligible := true
		for reference in reference_cells:
			if _manhattan_distance(cell, reference) < MIN_DUNGEON_ENTRANCE_DISTANCE:
				eligible = false
				break
		if eligible:
			eligible_cells.append(cell)
	return eligible_cells


func _get_entrance_reference_cells() -> Array[Vector2i]:
	var reference_cells: Array[Vector2i] = [starting_position]
	for entrance in _generated_entrances:
		var local_position := tile_map_layer.to_local(entrance.global_position)
		reference_cells.append(tile_map_layer.local_to_map(local_position))
	return reference_cells


func _instantiate_dungeon_entrance(dungeon_id: String, entrance_label: String, cell: Vector2i) -> DungeonEntrance:
	var entrance: DungeonEntrance = DUNGEON_ENTRANCE_SCENE.instantiate()
	entrance.dungeon_id = dungeon_id
	entrance.entrance_label = entrance_label
	entrance.dungeon_entered.connect(_on_dungeon_entered)
	entrance.global_position = tile_map_layer.to_global(tile_map_layer.map_to_local(cell))
	return entrance


func _find_closest_cell(cells: Array[Vector2i]) -> Vector2i:
	var closest := cells[0]
	var min_distance := _manhattan_distance(closest, starting_position)
	for cell in cells:
		var distance := _manhattan_distance(cell, starting_position)
		if distance < min_distance:
			closest = cell
			min_distance = distance
	return closest


func _manhattan_distance(cell_a: Vector2i, cell_b: Vector2i) -> int:
	return absi(cell_a.x - cell_b.x) + absi(cell_a.y - cell_b.y)


func _is_starting_overworld() -> bool:
	return GameSession.dungeon == null


func _place_player() -> void:
	if _is_starting_overworld():
		player.global_position = tile_map_layer.to_global(tile_map_layer.map_to_local(starting_position))
		return
	var active_dungeon: Dungeon = GameSession.dungeon
	var entrance := get_dungeon_entrance(active_dungeon.dungeon_id)
	if entrance == null:
		push_error("No overworld entrance exists for dungeon '%s'." % active_dungeon.dungeon_id)
		get_tree().call_deferred("change_scene_to_file", START_MENU_SCENE)
		return
	entrance.call("place_player", player)


func _on_dungeon_entered(dungeon_id: String) -> void:
	if not GameSession.select_procedural_dungeon(dungeon_id):
		return
	get_tree().call_deferred("change_scene_to_file", PROCEDURAL_WORLD_SCENE)
