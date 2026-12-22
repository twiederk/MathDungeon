class_name Quest


var id: String
var title: String
var hint: String
var achievement_id: String

var number_format: NumberFormat = NumberFormat.new()


func _init(p_id: String, p_title: String, p_hint: String, p_achievement_id: String = "") -> void:
	id = p_id
	title = p_title
	hint = p_hint
	achievement_id = p_achievement_id


func get_title() -> String:
	if achievement_id.is_empty():
		return title

	var achievement = AchievementManager.ACHIEVEMENTS[achievement_id]
	return str(title, " (+%s Punkte)" % number_format.format(achievement.bonus))
