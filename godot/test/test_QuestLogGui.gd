extends GutTest

const QUEST_LOG_GUI_SCENE := preload("res://quests/quest_log_gui.tscn")


func after_each():
	GameSession.reset()
	AchievementManager.reset()


func test_classic_quest_log_keeps_the_seven_classic_rows():
	# arrange
	GameSession.run_type = GameSession.RunType.CLASSIC
	var quest_log_gui: QuestLogGui = add_child_autofree(QUEST_LOG_GUI_SCENE.instantiate())

	# act
	quest_log_gui._show_menu()

	# assert
	assert_eq(7, quest_log_gui.quest_list.get_child_count())
	assert_eq(
		"Erobere 4 Dungeons (+2.000 Punkte)",
		quest_log_gui.quest_list.get_child(0).get_node("TextBox/TitleLabel").text
	)


func test_procedural_quest_log_renders_only_current_floor_objectives():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	var boss: Enemy = autofree(Enemy.new())
	boss.stats = EnemyStats.new()
	boss.stats.category = EnemyStats.Category.BOSS
	boss.stats.name = "Test-Boss"
	boss.stats.level = 1
	AchievementManager.register_generated_boss(1, 1, boss)
	var normal_enemy: Enemy = autofree(Enemy.new())
	normal_enemy.stats = EnemyStats.new()
	var enemies: Array[Enemy] = [normal_enemy, boss]
	var dungeon := Dungeon.new(
		null,
		Vector2i.ZERO,
		Vector2i.ONE,
		[],
		[],
		enemies,
		[]
	)
	var quest_log_gui: QuestLogGui = add_child_autofree(QUEST_LOG_GUI_SCENE.instantiate())

	# act
	quest_log_gui._show_menu(dungeon)

	# assert
	assert_eq(2, quest_log_gui.quest_list.get_child_count())
	assert_eq("Ebene säubern", quest_log_gui.quest_list.get_child(0).get_node("TextBox/TitleLabel").text)
	assert_eq("Besiege Test-Boss (+500 Punkte)", quest_log_gui.quest_list.get_child(1).get_node("TextBox/TitleLabel").text)
