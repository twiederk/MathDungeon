extends GutTest

const QUIZ_DIALOG_SCENE = preload("res://quiz/quiz_dialog.tscn")
const STATS_SHEET_SCENE = preload("res://gui/stats_sheet.tscn")

var quiz_dialog: QuizDialog
var enemy: Enemy


func before_each():
	quiz_dialog = add_child_autofree(QUIZ_DIALOG_SCENE.instantiate())
	enemy = autofree(Enemy.new())
	enemy.stats = EnemyStats.new()
	enemy.stats.name = "Zombie"


func after_each():
	GameSession.display_state = GameSession.DisplayState.NONE
	quiz_dialog = null
	enemy = null


func test_opening_quiz_displays_enemy_name_above_health_meter():
	# arrange
	var enemy_name_label: Label = quiz_dialog.enemy_stats_sheet.get_node("VBoxContainer/NameLabel")
	var health_meter_widget: HealthMeterWidget = quiz_dialog.enemy_stats_sheet.get_node("VBoxContainer/HealthMeterWidget")

	# act
	quiz_dialog.open_for(enemy)

	# assert
	assert_true(enemy_name_label.visible)
	assert_eq(enemy_name_label.text, enemy.stats.name)
	assert_lt(enemy_name_label.get_index(), health_meter_widget.get_index())


func test_stats_sheet_displays_player_name():
	# arrange
	var stats_sheet: StatsSheet = add_child_autofree(STATS_SHEET_SCENE.instantiate())
	var name_label: Label = stats_sheet.get_node("VBoxContainer/NameLabel")

	# act
	stats_sheet.update_stats(4, 5, 1, 0, "Alex")

	# assert
	assert_true(name_label.visible)
	assert_eq(name_label.text, "Alex")
