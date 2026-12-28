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

const NO_SEED := 0
const FIRST_PROCEDURAL_LEVEL := DungeonGenerator.FIRST_PROCEDURAL_LEVEL
const FIRST_PROCEDURAL_LEVEL_SIZE := DungeonGenerator.FIRST_PROCEDURAL_LEVEL_SIZE
const FIRST_PROCEDURAL_LEVEL_SPLITS := DungeonGenerator.FIRST_PROCEDURAL_LEVEL_SPLITS
const GOBLIN_DUNGEON_ID := "goblin"
const SLIME_DUNGEON_ID := "slime"
const PROCEDURAL_CLEAR_BONUSES := {3: 500, 4: 1000, 5: 2000}


signal score_changed
signal display_state_changed(state: int)
signal simulation_running_changed(running: bool)
signal highscore_rank_changed(rank: int)


var difficulty_level: DifficultyLevel = DifficultyLevel.NORMAL
var world_seed: int = NO_SEED
var procedural_level: int = FIRST_PROCEDURAL_LEVEL
var dungeon_generator := DungeonGenerator.new()
var dungeons: Array[Dungeon] = []
var dungeon: Dungeon
var procedural_spawn_at_end: bool = false
var highscore_rank: int = HighscoreManager.NO_RANK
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
	reset_procedural_progression()


func get_or_create_world_seed() -> int:
	while world_seed == NO_SEED:
		world_seed = randi()
	return world_seed


func start_procedural_run() -> bool:
	AchievementManager.reset()
	reset_procedural_progression()
	var goblin_dungeon := dungeon_generator.generate_dungeon(EnemyGenerator.ENEMY_CATALOG, GOBLIN_DUNGEON_ID)
	var slime_dungeon := dungeon_generator.generate_dungeon(EnemyGenerator.SLIME_CATALOG, SLIME_DUNGEON_ID)
	dungeons.assign([goblin_dungeon, slime_dungeon])
	_register_planned_bosses()
	return true


func select_procedural_dungeon(dungeon_id: String) -> bool:
	for planned_dungeon in dungeons:
		if planned_dungeon.dungeon_id != dungeon_id:
			continue
		dungeon = planned_dungeon
		procedural_level = FIRST_PROCEDURAL_LEVEL
		procedural_spawn_at_end = false
		return true
	push_error("Unknown procedural dungeon identity: %s." % dungeon_id)
	return false


func reset_procedural_progression() -> void:
	procedural_level = FIRST_PROCEDURAL_LEVEL
	dungeon = null
	dungeons.clear()
	procedural_spawn_at_end = false


func _register_planned_bosses() -> void:
	for planned_dungeon in dungeons:
		for floor_index in range(1, planned_dungeon.get_floor_count() + 1):
			var boss_stats := planned_dungeon.get_boss_stats(floor_index)
			if boss_stats != null:
				AchievementManager.register_planned_boss(
					planned_dungeon.dungeon_id,
					floor_index,
					boss_stats
				)


func get_procedural_floor_config(level_index: int) -> FloorConfig:
	if dungeon == null:
		push_error("No procedural dungeon is active.")
		return null
	return dungeon.get_floor_config(level_index)


func get_procedural_clear_bonus(splits: int) -> int:
	return PROCEDURAL_CLEAR_BONUSES[clampi(splits, 3, 5)]


func get_procedural_level() -> int:
	return procedural_level


func set_procedural_level(level_index: int) -> void:
	procedural_level = level_index


func is_procedural_spawn_at_end() -> bool:
	return procedural_spawn_at_end


func set_procedural_spawn_at_end(spawn_at_end: bool) -> void:
	procedural_spawn_at_end = spawn_at_end


func mark_procedural_enemy_cleared(level_index: int, generated_index: int) -> void:
	dungeon.mark_enemy_cleared(level_index, generated_index)


func mark_procedural_item_picked_up(level_index: int, generated_index: int) -> void:
	dungeon.mark_item_picked_up(level_index, generated_index)


func is_procedural_enemy_cleared(level_index: int, generated_index: int) -> bool:
	return dungeon.is_enemy_cleared(level_index, generated_index)


func is_procedural_item_picked_up(level_index: int, generated_index: int) -> bool:
	return dungeon.is_item_picked_up(level_index, generated_index)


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
