class_name ProceduralOverworld
extends WorldLevel


const TERRAIN_SET_ID: int = 1
const SAND_TERRAIN_ID: int = 1
const DIRT_TERRAIN_ID: int = 2
const MAP_WIDTH: int = 40
const MAP_HEIGHT: int = 24
const TILE_SIZE: int = 16
const PLAYER_START_CELL := Vector2i(20, 19)
const DUNGEON_ENTRANCE_SCRIPT = preload("res://locations/dungeon_entrance.gd")
const PROCEDURAL_WORLD_SCENE_PATH := "res://procedural/proc_gen_world.tscn"

@onready var locations_root: Node2D = $Locations


func _ready() -> void:
	_build_overworld()
	_connect_entrances()
	super._ready()
	_place_player_at_active_entrance()


func get_dungeon_entrance(dungeon_id: String) -> Area2D:
	for child in locations_root.get_children():
		if child.get_script() == DUNGEON_ENTRANCE_SCRIPT and child.get("dungeon_id") == dungeon_id:
			return child as Area2D
	return null


func _build_overworld() -> void:
	var ground_cells: Array[Vector2i] = []
	for y in range(MAP_HEIGHT):
		for x in range(MAP_WIDTH):
			ground_cells.append(Vector2i(x, y))
	tile_map_layer.set_cells_terrain_connect(ground_cells, TERRAIN_SET_ID, SAND_TERRAIN_ID)

	var path_cells: Array[Vector2i] = []
	for y in range(8, PLAYER_START_CELL.y + 1):
		path_cells.append(Vector2i(20, y))
	for x in range(10, 30):
		path_cells.append(Vector2i(x, 15))
	for y in range(8, 16):
		path_cells.append(Vector2i(10, y))
		path_cells.append(Vector2i(29, y))
	tile_map_layer.set_cells_terrain_connect(path_cells, TERRAIN_SET_ID, DIRT_TERRAIN_ID)

	player.position = Vector2(
		PLAYER_START_CELL.x * TILE_SIZE + TILE_SIZE / 2,
		PLAYER_START_CELL.y * TILE_SIZE + TILE_SIZE / 2
	)


func _connect_entrances() -> void:
	for child in locations_root.get_children():
		if child.get_script() == DUNGEON_ENTRANCE_SCRIPT:
			child.connect("activated", _on_entrance_activated)


func _place_player_at_active_entrance() -> void:
	var active_dungeon: Dungeon = GameSession.procedural_game_session.dungeon
	if active_dungeon == null:
		return
	var entrance := get_dungeon_entrance(active_dungeon.dungeon_id)
	if entrance == null:
		push_error("No overworld entrance exists for dungeon '%s'." % active_dungeon.dungeon_id)
		return
	entrance.call("place_player", player)


func _on_entrance_activated(dungeon_id: String) -> void:
	if not GameSession.select_procedural_dungeon(dungeon_id):
		return
	get_tree().call_deferred("change_scene_to_file", PROCEDURAL_WORLD_SCENE_PATH)
