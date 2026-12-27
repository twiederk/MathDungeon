extends Node


signal achievement_unlocked(achievement: Achievement)


class Achievement:
	var title: String
	var desc: String
	var target: int
	var type: String
	var badge_graphic: String
	var bonus: int
	var repeatable: bool
	
	func _init(p_title: String, p_desc: String, p_target: int, p_type: String, p_badge_graphic: String = "", p_bonus: int = 0, p_repeatable: bool = false) -> void:
		title = p_title
		desc = p_desc
		target = p_target
		type = p_type
		badge_graphic = p_badge_graphic
		bonus = p_bonus
		repeatable = p_repeatable


var ACHIEVEMENTS = {
	"dungeon": Achievement.new("Dungeon gesäubert!", "Besiege alle Gegner eines Dungeons", 1, "dungeon", "conquere_dungeon.png", 500, true),
}

var unlocked_achievements: Array[String] = []
var progress: Dictionary = {
	"score": 0,
	"dungeon": 0,
}

var recent_unlocks: Array[String] = []
const MAX_RECENT: int = 5

var _locations: Dictionary = {}
var generated_boss_quests: Array[Quest] = []
var _generated_boss_achievement_ids: Array[String] = []

const GENERATED_BOSS_ACHIEVEMENT_META := "generated_boss_achievement_id"


func clear_locations() -> void:
	_locations.clear()


func register_planned_boss(dungeon_id: String, level_index: int, stats: EnemyStats) -> String:
	var achievement_id := _get_generated_boss_achievement_id(dungeon_id, level_index)
	if achievement_id not in _generated_boss_achievement_ids:
		var display_name := stats.name
		var bonus := 400 + (100 * stats.level)
		ACHIEVEMENTS[achievement_id] = Achievement.new(
			"%s besiegt!" % display_name,
			"Du hast %s auf Ebene %d besiegt." % [display_name, level_index],
			1,
			"generated_boss",
			"",
			bonus
		)
		generated_boss_quests.append(Quest.new(
			achievement_id,
			"Besiege %s" % display_name,
			"Finde und besiege %s auf Ebene %d." % [display_name, level_index],
			achievement_id
		))
		_generated_boss_achievement_ids.append(achievement_id)
	return achievement_id


func link_generated_boss(dungeon_id: String, level_index: int, enemy: Enemy) -> void:
	var achievement_id := _get_generated_boss_achievement_id(dungeon_id, level_index)
	if achievement_id not in _generated_boss_achievement_ids:
		push_error("No planned boss quest for dungeon %s floor %d." % [dungeon_id, level_index])
		return
	enemy.set_meta(GENERATED_BOSS_ACHIEVEMENT_META, achievement_id)


func _get_generated_boss_achievement_id(dungeon_id: String, level_index: int) -> String:
	return "generated_boss_%s_%d" % [dungeon_id, level_index]


func register_locations(enemies: Array) -> void:
	for enemy in enemies:
		if enemy is not Enemy or enemy.location == "":
			continue
		if not _locations.has(enemy.location):
			_locations[enemy.location] = {"remaining_enemies": {}, "bonus": -1}
		var remaining: Dictionary = _locations[enemy.location].remaining_enemies
		remaining[enemy.get_instance_id()] = true


func register_location_bonus(location: String, bonus: int) -> void:
	if _locations.has(location):
		_locations[location].bonus = bonus


func track_score(new_score: int) -> void:
	_set_progress("score", new_score)


func track_enemy_defeat(enemy: Enemy) -> void:
	_track_location_defeat(enemy)
	_track_generated_boss_defeat(enemy)


func _track_generated_boss_defeat(enemy: Enemy) -> void:
	var achievement_id: String = enemy.get_meta(GENERATED_BOSS_ACHIEVEMENT_META, "")
	if achievement_id in _generated_boss_achievement_ids:
		_unlock_achievement(achievement_id)


func _track_location_defeat(enemy: Enemy) -> void:
	var location := enemy.location
	if not _locations.has(location):
		return
	var location_data: Dictionary = _locations[location]
	var remaining: Dictionary = location_data.remaining_enemies
	if not remaining.erase(enemy.get_instance_id()):
		return
	if not remaining.is_empty():
		return
	var bonus: int = location_data.bonus
	_locations.erase(location)
	if not location.begins_with("dungeon"):
		return
	progress["dungeon"] += 1
	_check_progress_achievements("dungeon", {"dungeon": bonus})


func _set_progress(type: String, value: int) -> void:
	progress[type] = value
	_check_progress_achievements(type)


func _check_progress_achievements(type: String, bonus_overrides: Dictionary = {}) -> void:
	var current = progress.get(type, 0)
	var to_unlock: Array[String] = []
	
	for achievement_id in ACHIEVEMENTS:
		var achievement = ACHIEVEMENTS[achievement_id]
		if achievement.type == type:
			if current >= achievement.target and _can_unlock(achievement_id):
				to_unlock.append(achievement_id)
	
	# unlocking may re-enter this function via score bonuses, so collect first
	for achievement_id in to_unlock:
		_unlock_achievement(achievement_id, bonus_overrides.get(achievement_id, -1))


func _can_unlock(achievement_id: String) -> bool:
	return achievement_id not in unlocked_achievements or ACHIEVEMENTS[achievement_id].repeatable


func _unlock_achievement(achievement_id: String, bonus_override: int = -1) -> void:
	if not _can_unlock(achievement_id):
		return
	
	if achievement_id not in unlocked_achievements:
		unlocked_achievements.append(achievement_id)
	recent_unlocks.append(achievement_id)
	if recent_unlocks.size() > MAX_RECENT:
		recent_unlocks.pop_front()
	
	var achievement = ACHIEVEMENTS[achievement_id]
	if bonus_override >= 0:
		achievement = Achievement.new(achievement.title, achievement.desc, achievement.target, achievement.type, achievement.badge_graphic, bonus_override, achievement.repeatable)
	achievement_unlocked.emit(achievement)


func get_recent_unlocks() -> Array[String]:
	return recent_unlocks


func reset() -> void:
	unlocked_achievements.clear()
	progress = {"score": 0, "dungeon": 0}
	recent_unlocks.clear()
	clear_locations()
	for achievement_id in _generated_boss_achievement_ids:
		ACHIEVEMENTS.erase(achievement_id)
	_generated_boss_achievement_ids.clear()
	generated_boss_quests.clear()
