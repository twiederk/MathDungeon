extends Node


enum DifficultyLevel {
	NORMAL,
	HARD
}

enum DisplayState {
	NONE,
	QUIZ_DIALOG,
	PAUSE_MENU,
	QUEST_LOG,
	CHARACTER_SHEET
}

enum RunType {
	CLASSIC,
	PROCEDURAL
}

const NO_SEED := 0


signal score_changed
signal display_state_changed(state: int)
signal simulation_running_changed(running: bool)
signal highscore_rank_changed(rank: int)


var difficulty_level: DifficultyLevel = DifficultyLevel.NORMAL
var world_seed: int = NO_SEED
var procedural_game_session := ProceduralGameSession.new()
var highscore_rank: int = HighscoreManager.NO_RANK
var run_type: RunType = RunType.CLASSIC
var display_state: int = DisplayState.NONE:
	set(value):
		if display_state == value:
			return
		display_state = value
		display_state_changed.emit(value)
		simulation_running_changed.emit(is_simulation_running())


var score: int = 0:
	set(value):
		score = value
		score_changed.emit()


var correct_answers: int = 0


func _ready() -> void:
	AchievementManager.achievement_unlocked.connect(_on_achievement_unlocked)


func reset() -> void:
	score = 0
	correct_answers = 0
	highscore_rank = HighscoreManager.NO_RANK
	display_state = DisplayState.NONE
	world_seed = NO_SEED
	run_type = RunType.CLASSIC
	procedural_game_session.reset_procedural_progression()


func start_classic_run() -> void:
	run_type = RunType.CLASSIC


func get_or_create_world_seed() -> int:
	while world_seed == NO_SEED:
		world_seed = randi()
	return world_seed


func start_procedural_run() -> bool:
	run_type = RunType.PROCEDURAL
	AchievementManager.reset()
	if not procedural_game_session.start_procedural_run():
		return false
	_register_planned_bosses()
	return true


func select_procedural_dungeon(dungeon_id: String) -> bool:
	return procedural_game_session.select_dungeon(dungeon_id)


func _register_planned_bosses() -> void:
	for dungeon in procedural_game_session.dungeons:
		for floor_index in range(1, dungeon.get_floor_count() + 1):
			var boss_stats := dungeon.get_boss_stats(floor_index)
			if boss_stats != null:
				AchievementManager.register_planned_boss(
					dungeon.dungeon_id,
					floor_index,
					boss_stats
				)


func get_procedural_floor_config(level_index: int) -> FloorConfig:
	return procedural_game_session.get_procedural_floor_config(level_index)


func get_procedural_clear_bonus(splits: int) -> int:
	return procedural_game_session.get_procedural_clear_bonus(splits)


func get_procedural_level() -> int:
	return procedural_game_session.procedural_level


func set_procedural_level(level_index: int) -> void:
	procedural_game_session.procedural_level = level_index


func is_procedural_spawn_at_end() -> bool:
	return procedural_game_session.procedural_spawn_at_end


func set_procedural_spawn_at_end(spawn_at_end: bool) -> void:
	procedural_game_session.procedural_spawn_at_end = spawn_at_end


func mark_procedural_enemy_cleared(level_index: int, generated_index: int) -> void:
	procedural_game_session.mark_enemy_cleared(level_index, generated_index)


func mark_procedural_item_picked_up(level_index: int, generated_index: int) -> void:
	procedural_game_session.mark_item_picked_up(level_index, generated_index)


func is_procedural_enemy_cleared(level_index: int, generated_index: int) -> bool:
	return procedural_game_session.is_enemy_cleared(level_index, generated_index)


func is_procedural_item_picked_up(level_index: int, generated_index: int) -> bool:
	return procedural_game_session.is_item_picked_up(level_index, generated_index)


func is_hard() -> bool:
	return difficulty_level == DifficultyLevel.HARD


func is_simulation_running() -> bool:
	return display_state == DisplayState.NONE


func toggle_difficulty_level() -> void:
	if difficulty_level == DifficultyLevel.NORMAL:
		difficulty_level = DifficultyLevel.HARD
	else:
		difficulty_level = DifficultyLevel.NORMAL


func add_score(points: int) -> void:
	score += points
	var new_rank := HighscoreManager.get_rank(score)
	if new_rank != highscore_rank:
		highscore_rank = new_rank
		highscore_rank_changed.emit(highscore_rank)
	AchievementManager.track_score(score)


func _on_achievement_unlocked(achievement: AchievementManager.Achievement) -> void:
	if achievement.bonus > 0:
		add_score(achievement.bonus)
