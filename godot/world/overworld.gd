class_name Overworld
extends WorldLevel


const PROCEDURAL_WORLD_SCENE := "res://world/proc_gen_world.tscn"
const TILE_SIZE: int = 16
const PLAYER_START_CELL := Vector2i(20, 19)

@onready var locations_root: Node2D = $Locations


func _ready() -> void:
	player.position = Vector2(PLAYER_START_CELL.x * TILE_SIZE, PLAYER_START_CELL.y * TILE_SIZE)
	_connect_entrances()
	super._ready()
	_place_player_at_active_entrance()


func get_dungeon_entrance(dungeon_id: String) -> Area2D:
	for child in locations_root.get_children():
		if child is DungeonEntrance and child.dungeon_id == dungeon_id:
			return child as Area2D
	return null


func _connect_entrances() -> void:
	for child in locations_root.get_children():
		if child is DungeonEntrance:
			child.connect("dungeon_entered", _on_dungeon_entered)


func _place_player_at_active_entrance() -> void:
	var active_dungeon: Dungeon = GameSession.dungeon
	if active_dungeon == null:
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
