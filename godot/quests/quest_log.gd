class_name QuestLog


enum Status {
	OPEN,
	COMPLETED
}


const PROCEDURAL_FLOOR_CLEAR_QUEST_ID := "procedural_floor_clear"

var quests: Array[Quest] = []
var _procedural_enemy_count: int = 0
var _procedural_level_index: int = 0


func _init(procedural_enemy_count: int = 0, procedural_level_index: int = -1) -> void:
	if GameSession.run_type == GameSession.RunType.PROCEDURAL:
		_initialize_procedural_quests(
			procedural_enemy_count,
			procedural_level_index
		)
	else:
		_initialize_classic_quests()


func _initialize_procedural_quests(
	procedural_enemy_count: int,
	procedural_level_index: int
) -> void:
	_procedural_enemy_count = procedural_enemy_count
	_procedural_level_index = procedural_level_index
	if _procedural_level_index < 1:
		_procedural_level_index = GameSession.get_procedural_level()
	quests.append(Quest.new(
		PROCEDURAL_FLOOR_CLEAR_QUEST_ID,
		"Ebene säubern",
		"Besiege alle Gegner dieser Ebene."
	))


func _initialize_classic_quests() -> void:
	quests = [
		Quest.new("dungeon", "Erobere 4 Dungeons", "Besiege alle Bewohner von 4 Dungeons.", "dungeon_4"),
		Quest.new("woodland_mansion", "Erobere das Waldanwesen", "Besiege alle Bewohner des Waldanwesens.", "woodland_mansion"),
		Quest.new("lighter", "Aktivere das Nether-Portal", "Finde das Feuerzeug und aktiviere das Nether-Portal.", "lighter"),
		Quest.new("nether", "Betritt den Nether", "Durchschreite das aktivierte Nether-Portal.", "nether"),
		Quest.new("nether_fortress", "Erobere die Nether-Festung", "Besiege alle Bewohner der Nether-Festung.", "nether_fortress"),
		Quest.new("eyes_of_ender", "Aktiviere das Endportal", "Sammle 12 Enderaugen, um das Endportal zu aktivieren.", "eyes_12"),
		Quest.new("enderdragon", "Besiege den Enderdrachen", "Durchschreite das Endportal und besiege den Enderdrachen.", "enderdragon"),
	]


func get_quests() -> Array[Quest]:
	var all_quests := quests.duplicate()
	all_quests.append_array(AchievementManager.generated_boss_quests)
	return all_quests


func get_status(quest: Quest) -> Status:
	if not quest.achievement_id.is_empty():
		if quest.achievement_id in AchievementManager.unlocked_achievements:
			return Status.COMPLETED
		return Status.OPEN

	var progress := get_progress(quest)
	if progress.y == 0 or progress.x >= progress.y:
		return Status.COMPLETED
	return Status.OPEN


func is_completed(quest: Quest) -> bool:
	return get_status(quest) == Status.COMPLETED


func get_progress(quest: Quest) -> Vector2i:
	if quest.achievement_id.is_empty():
		return _get_procedural_progress(quest.id)
	var achievement = AchievementManager.ACHIEVEMENTS[quest.achievement_id]
	var current = AchievementManager.progress.get(achievement.type, 0)
	return Vector2i(mini(current, achievement.target), achievement.target)


func has_progress_bar(quest: Quest) -> bool:
	if quest.achievement_id.is_empty():
		return get_progress(quest).y > 1
	return AchievementManager.ACHIEVEMENTS[quest.achievement_id].target > 1


func _get_procedural_progress(quest_id: String) -> Vector2i:
	if quest_id == PROCEDURAL_FLOOR_CLEAR_QUEST_ID:
		var defeated_count := 0
		for enemy_index in range(_procedural_enemy_count):
			if GameSession.is_procedural_enemy_cleared(_procedural_level_index, enemy_index):
				defeated_count += 1
		return Vector2i(defeated_count, _procedural_enemy_count)

	push_error("Unknown procedural quest id: %s" % quest_id)
	return Vector2i.ZERO
