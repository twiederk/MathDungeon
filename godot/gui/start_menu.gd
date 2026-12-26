class_name StartMenu
extends Control

@onready var start_button: Button = $CenterContainer/VBoxContainer/StartGenericButton


func _ready():
	SaveManager.load_and_activate_character(CharacterManager.current.id)
	_heal_current_character()
	start_button.grab_focus()


func _heal_current_character() -> void:
	CharacterManager.current.hit_points = CharacterManager.current.max_hit_points


func _on_start_generic_button_pressed():
	GameSession.difficulty_level = GameSession.DifficultyLevel.NORMAL
	GameSession.game_mode = GameSession.GameMode.NORMAL
	GameSession.reset()
	var dungeon_generation_failed := GameSession.start_procedural_run() == null
	if dungeon_generation_failed:
		return
	CharacterManager.start_rpg_character()
	GameSession.start_run()
	get_tree().change_scene_to_file("res://procedural/proc_gen_world.tscn")


func _on_highscores_button_pressed():
	get_tree().change_scene_to_file("res://gui/highscore_gui.tscn")


func _on_quit_button_pressed():
	get_tree().quit()
