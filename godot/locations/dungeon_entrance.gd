class_name DungeonEntrance
extends Area2D


signal activated(dungeon_id: String)

@export var dungeon_id: String = ""
@export var entrance_label: String = ""

var _ignore_player_until_exit := false

@onready var name_label: Label = $NameLabel


func _ready() -> void:
	if dungeon_id.is_empty():
		push_error("%s requires a dungeon identity." % name)
	if entrance_label.is_empty():
		push_error("%s requires a display label." % name)
	name_label.text = entrance_label


func place_player(player: Player) -> void:
	_ignore_player_until_exit = true
	player.global_position = global_position


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player" or _ignore_player_until_exit:
		return
	activated.emit(dungeon_id)


func _on_body_exited(body: Node2D) -> void:
	if body.name != "Player":
		return
	_ignore_player_until_exit = false
