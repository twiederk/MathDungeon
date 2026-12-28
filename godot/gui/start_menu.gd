class_name StartMenu
extends Control

@onready var start_button: Button = $CenterContainer/VBoxContainer/StartGenericButton


func _ready():
	_heal_current_character()
	start_button.grab_focus()


func _heal_current_character() -> void:
	CharacterManager.current.hit_points = CharacterManager.current.max_hit_points


func _on_start_generic_button_pressed():
	GameSession.difficulty_level = GameSession.DifficultyLevel.NORMAL
	GameSession.reset()
	if not _start_procedural_run():
		return
	CharacterManager.start_rpg_character()
	get_tree().change_scene_to_file("res://world/overworld.tscn")


func _start_procedural_run() -> bool:
	return GameSession.start_procedural_run()


func _on_highscores_button_pressed():
	get_tree().change_scene_to_file("res://gui/highscore_gui.tscn")


func _on_quit_button_pressed():
	get_tree().quit()
