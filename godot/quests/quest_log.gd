class_name QuestLog


enum Status {
	OPEN,
	COMPLETED
}


var quests: Array[Quest] = []
var _floor_indices: Dictionary[String, int] = {}
var _dungeon: Dungeon


func _init(include_procedural_quests: bool = true) -> void:
	if GameSession.run_type == GameSession.RunType.PROCEDURAL and include_procedural_quests:
		_initialize_procedural_quests()


func _initialize_procedural_quests() -> void:
	_dungeon = GameSession.procedural_game_session.dungeon
	if _dungeon == null:
		push_error("Procedural quest log requires an active dungeon.")
		return
	quests = _dungeon.get_floor_quests()
	for index in quests.size():
		_floor_indices[quests[index].id] = index + 1


func get_quests() -> Array[Quest]:
	var all_quests := quests.duplicate()
	if _dungeon != null:
		var boss_achievement_prefix := "generated_boss_%s_" % _dungeon.dungeon_id
		for quest in AchievementManager.generated_boss_quests:
			if quest.achievement_id.begins_with(boss_achievement_prefix):
				all_quests.append(quest)
	return all_quests


func get_status(quest: Quest) -> Status:
	if not quest.achievement_id.is_empty():
		if quest.achievement_id in AchievementManager.unlocked_achievements:
			return Status.COMPLETED
		return Status.OPEN

	var progress := get_progress(quest)
	if progress.y < 0:
		return Status.OPEN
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
	if _floor_indices.has(quest_id):
		var floor_index := _floor_indices[quest_id]
		var enemy_count := _dungeon.get_floor_enemy_count(floor_index)
		if enemy_count == Dungeon.UNKNOWN_FLOOR_ENEMY_COUNT:
			return Vector2i(0, Dungeon.UNKNOWN_FLOOR_ENEMY_COUNT)
		var defeated_count := 0
		for enemy_index in range(enemy_count):
			if _dungeon.is_enemy_cleared(floor_index, enemy_index):
				defeated_count += 1
		return Vector2i(defeated_count, enemy_count)

	push_error("Unknown procedural quest id: %s" % quest_id)
	return Vector2i(0, -1)
