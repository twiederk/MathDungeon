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
	GameSession.game_mode = GameSession.GameMode.NORMAL
	GameSession.reset()
	if not GameSession.start_procedural_run():
		return
	CharacterManager.start_rpg_character()
	GameSession.start_run()
	get_tree().change_scene_to_file("res://locations/procedural_overworld.tscn")


func _on_highscores_button_pressed():
	get_tree().change_scene_to_file("res://gui/highscore_gui.tscn")


func _on_quit_button_pressed():
	get_tree().quit()
