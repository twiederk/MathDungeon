class_name Overworld
extends WorldLevel


const PROCEDURAL_WORLD_SCENE := "res://world/proc_gen_world.tscn"
const TILE_SIZE: int = 16
const PLAYER_START_CELL := Vector2i(20, 19)

const OVERWORLD_TILESET_ID: int = 0
const WATER_LEVEL: float = 0.0
const GRASS_LEVEL: float = 0.2
const HILLS_LEVEL: float = 0.4
const MOUNTAINS_LEVEL: float = 0.6
const WATER_TERRAIN_ID: int = 1
const GRASS_TERRAIN_ID: int = 0
const HILLS_TERRAIN_ID: int = 3
const MOUNTAINS_TERRAIN_ID: int = 4

@export var noise_texture: NoiseTexture2D
@export var width: int = 64
@export var height: int = 64

@onready var locations_root: Node2D = $Locations


func _ready() -> void:
	var seed_value = GameSession.get_or_create_world_seed()
	_generate_overworld_terrain(seed_value)
	_connect_entrances()
	super._ready()
	_place_player()


func get_dungeon_entrance(dungeon_id: String) -> Area2D:
	for child in locations_root.get_children():
		if child is DungeonEntrance and child.dungeon_id == dungeon_id:
			return child as Area2D
	return null


func _connect_entrances() -> void:
	for child in locations_root.get_children():
		if child is DungeonEntrance:
			child.connect("dungeon_entered", _on_dungeon_entered)


func _generate_overworld_terrain(seed_value: int) -> void:
	var noise: Noise = noise_texture.noise
	noise.seed = seed_value
	
	var water_arr: Array[Vector2i] = []
	var grass_arr: Array[Vector2i] = []
	var hills_arr: Array[Vector2i] = []
	var mountains_arr: Array[Vector2i] = []
	
	for x in range(width):
		for y in range(height):
			var noise_val: float = noise.get_noise_2d(x, y)
			var tile_pos: Vector2i = Vector2i(x, y)
			
			if noise_val <= WATER_LEVEL:
				water_arr.append(tile_pos)
			elif noise_val <= GRASS_LEVEL:
				grass_arr.append(tile_pos)
			elif noise_val <= HILLS_LEVEL:
				hills_arr.append(tile_pos)
			else:
				mountains_arr.append(tile_pos)
	
	_place_terrain(water_arr, grass_arr, hills_arr, mountains_arr)


func _place_terrain(water_arr: Array[Vector2i], grass_arr: Array[Vector2i], hills_arr: Array[Vector2i], mountains_arr: Array[Vector2i]) -> void:
	tile_map_layer.set_cells_terrain_connect(water_arr, OVERWORLD_TILESET_ID, WATER_TERRAIN_ID)
	tile_map_layer.set_cells_terrain_connect(grass_arr, OVERWORLD_TILESET_ID, GRASS_TERRAIN_ID)
	tile_map_layer.set_cells_terrain_connect(hills_arr, OVERWORLD_TILESET_ID, HILLS_TERRAIN_ID)
	tile_map_layer.set_cells_terrain_connect(mountains_arr, OVERWORLD_TILESET_ID, MOUNTAINS_TERRAIN_ID)


func _place_player() -> void:
	var active_dungeon: Dungeon = GameSession.dungeon
	if active_dungeon == null:
		player.position = Vector2(PLAYER_START_CELL.x * TILE_SIZE, PLAYER_START_CELL.y * TILE_SIZE)
		return
	var entrance := get_dungeon_entrance(active_dungeon.dungeon_id)
	if entrance == null:
		push_error("No overworld entrance exists for dungeon '%s'." % active_dungeon.dungeon_id)
		return
	entrance.call("place_player", player)


func _on_dungeon_entered(dungeon_id: String) -> void:
	if not GameSession.select_procedural_dungeon(dungeon_id):
		return
	get_tree().call_deferred("change_scene_to_file", PROCEDURAL_WORLD_SCENE)
