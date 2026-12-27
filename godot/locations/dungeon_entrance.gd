class_name DungeonEntrance
extends Area2D


signal dungeon_entered(dungeon_id: String)

@export var dungeon_id: String = ""
@export var entrance_label: String = ""

var _ignore_player_until_exit := false

@onready var name_label: Label = $NameLabel


func _ready() -> void:
	name_label.text = entrance_label


func place_player(player: Player) -> void:
	_ignore_player_until_exit = true
	player.global_position = global_position


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player" or _ignore_player_until_exit:
		return
	dungeon_entered.emit(dungeon_id)


func _on_body_exited(body: Node2D) -> void:
	if body.name != "Player":
		return
	_ignore_player_until_exit = false
