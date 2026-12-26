class_name QuestLogGui
extends Control

const QUEST_ROW_SCENE := preload("res://quests/quest_row.tscn")
const PROCEDURAL_OVERWORLD_SCENE_PATH := "res://locations/procedural_overworld.tscn"


@onready var quest_list: VBoxContainer = $PanelContainer/MarginContainer/VBoxContainer/ScrollContainer/QuestList

var quest_log: QuestLog


func _ready() -> void:
	GameSession.display_state_changed.connect(_on_display_state_changed)
	_on_display_state_changed(GameSession.display_state)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("quest_log"):
		match GameSession.display_state:
			GameSession.DisplayState.NONE:
				GameSession.display_state = GameSession.DisplayState.QUEST_LOG
			GameSession.DisplayState.QUEST_LOG:
				GameSession.display_state = GameSession.DisplayState.NONE
			GameSession.DisplayState.CHARACTER_SHEET:
				GameSession.display_state = GameSession.DisplayState.QUEST_LOG


func _on_display_state_changed(state: int) -> void:
	if state == GameSession.DisplayState.QUEST_LOG:
		_show_menu(_get_current_dungeon())
	else:
		_hide_menu()


func _get_current_dungeon() -> DungeonFloor:
	var dungeon: DungeonFloor = null
	if GameSession.run_type == GameSession.RunType.PROCEDURAL:
		var procedural_world := get_tree().current_scene as ProcGenWorld
		if procedural_world != null:
			dungeon = procedural_world.dungeon_floor
	return dungeon


func _show_menu(dungeon: DungeonFloor = null) -> void:
	var selected_quest_log := _create_quest_log(dungeon)
	if selected_quest_log == null:
		return
	quest_log = selected_quest_log

	for child in quest_list.get_children():
		child.queue_free()
		quest_list.remove_child(child)
	
	for quest in quest_log.get_quests():
		_create_row(quest)
	
	visible = true


func _create_quest_log(dungeon: DungeonFloor = null) -> QuestLog:
	if GameSession.run_type == GameSession.RunType.CLASSIC:
		return QuestLog.new()

	if dungeon == null:
		var current_scene := get_tree().current_scene
		if (
			current_scene != null
			and current_scene.scene_file_path == PROCEDURAL_OVERWORLD_SCENE_PATH
		):
			return QuestLog.new(false)
		push_error("Procedural quest log requires an active generated dungeon.")
		return null

	return QuestLog.new()


func _hide_menu() -> void:
	visible = false


func _create_row(quest: Quest) -> void:
	var completed = quest_log.get_status(quest) == QuestLog.Status.COMPLETED
	var quest_row: QuestRow = QUEST_ROW_SCENE.instantiate()
	quest_list.add_child(quest_row)
	quest_row.setup(quest, completed, quest_log.get_progress(quest))
