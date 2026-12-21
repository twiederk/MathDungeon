extends GutTest

const QUEST_ROW_SCENE = preload("res://quests/quest_row.tscn")

var quest_log: QuestLog = null


func before_each():
	quest_log = QuestLog.new()


func after_each():
	AchievementManager.reset()
	GameSession.reset()
	CharacterManager.current.inventory.goods.clear()



func test_unlocking_the_achievement_completes_the_quest():
	# arrange
	var quest = _quest("lighter")
	
	# act
	CharacterManager.current.equip_good(_create_good("lighter"))
	
	# assert
	assert_eq(QuestLog.Status.COMPLETED, quest_log.get_status(quest))
	assert_true(quest_log.is_completed(quest))


func test_reset_reopens_all_quests():
	# arrange
	CharacterManager.current.equip_good(_create_good("lighter"))
	for i in 12:
		CharacterManager.current.equip_good(_create_good("eye_of_ender"))
	
	# act
	AchievementManager.reset()
	
	# assert
	assert_eq(QuestLog.Status.OPEN, quest_log.get_status(_quest("lighter")))
	assert_eq(QuestLog.Status.OPEN, quest_log.get_status(_quest("eyes_of_ender")))


func test_progress_of_a_counting_quest():
	# arrange
	var quest = _quest("eyes_of_ender")
	
	# act
	for i in 7:
		CharacterManager.current.equip_good(_create_good("eye_of_ender"))
	
	# assert
	assert_eq(Vector2i(7, 12), quest_log.get_progress(quest))
	assert_true(quest_log.has_progress_bar(quest))


func test_progress_is_capped_at_the_target():
	# arrange
	var quest = _quest("eyes_of_ender")
	
	# act
	for i in 15:
		CharacterManager.current.equip_good(_create_good("eye_of_ender"))
	
	# assert
	assert_eq(Vector2i(12, 12), quest_log.get_progress(quest))


func test_procedural_quest_log_excludes_classic_quests():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL

	# act
	var procedural_quest_log = QuestLog.new(2, [], 1)

	# assert
	assert_eq(1, procedural_quest_log.quests.size())
	assert_eq(QuestLog.PROCEDURAL_FLOOR_CLEAR_QUEST_ID, procedural_quest_log.quests[0].id)


func test_procedural_boss_quest_is_not_added_when_floor_has_no_boss():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	var boss_indices: Array[int] = []

	# act
	var procedural_quest_log = QuestLog.new(3, boss_indices, 3)

	# assert
	assert_eq(1, procedural_quest_log.quests.size())


func test_procedural_boss_quest_is_added_when_floor_has_a_boss():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	var boss_indices: Array[int] = [1]

	# act
	var procedural_quest_log = QuestLog.new(3, boss_indices, 3)

	# assert
	assert_eq(2, procedural_quest_log.quests.size())


func test_procedural_floor_clear_status_uses_current_floor_progress():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	GameSession.mark_procedural_enemy_cleared(1, 0)
	var procedural_quest_log = QuestLog.new(2, [], 1)
	var floor_quest = _quest_in_log(procedural_quest_log, QuestLog.PROCEDURAL_FLOOR_CLEAR_QUEST_ID)

	# act
	var status = procedural_quest_log.get_status(floor_quest)

	# assert
	assert_eq(QuestLog.Status.OPEN, status)
	assert_eq(Vector2i(1, 2), procedural_quest_log.get_progress(floor_quest))


func test_procedural_floor_clear_ignores_enemies_cleared_on_other_floors():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	GameSession.mark_procedural_enemy_cleared(2, 0)
	var procedural_quest_log = QuestLog.new(1, [], 1)
	var floor_quest = _quest_in_log(procedural_quest_log, QuestLog.PROCEDURAL_FLOOR_CLEAR_QUEST_ID)

	# act
	var status = procedural_quest_log.get_status(floor_quest)

	# assert
	assert_eq(QuestLog.Status.OPEN, status)
	assert_eq(Vector2i(0, 1), procedural_quest_log.get_progress(floor_quest))


func test_procedural_floor_clear_completes_when_all_current_floor_enemies_are_cleared():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	GameSession.mark_procedural_enemy_cleared(1, 0)
	GameSession.mark_procedural_enemy_cleared(1, 1)
	var procedural_quest_log = QuestLog.new(2, [], 1)
	var floor_quest = _quest_in_log(procedural_quest_log, QuestLog.PROCEDURAL_FLOOR_CLEAR_QUEST_ID)

	# act
	var status = procedural_quest_log.get_status(floor_quest)

	# assert
	assert_eq(QuestLog.Status.COMPLETED, status)
	assert_eq(Vector2i(2, 2), procedural_quest_log.get_progress(floor_quest))


func test_procedural_boss_quest_completes_when_current_floor_boss_is_defeated():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	GameSession.mark_procedural_enemy_cleared(3, 1)
	var procedural_quest_log = QuestLog.new(3, [1], 3)
	var boss_quest = _quest_in_log(procedural_quest_log, QuestLog.PROCEDURAL_BOSS_QUEST_ID)

	# act
	var status = procedural_quest_log.get_status(boss_quest)

	# assert
	assert_eq(QuestLog.Status.COMPLETED, status)


func test_procedural_boss_objective_stays_completed_after_returning_to_its_floor():
	# arrange
	GameSession.run_type = GameSession.RunType.PROCEDURAL
	GameSession.mark_procedural_enemy_cleared(3, 1)
	var procedural_quest_log = QuestLog.new(3, [1], 3)
	var boss_quest = _quest_in_log(procedural_quest_log, QuestLog.PROCEDURAL_BOSS_QUEST_ID)

	# act
	var status = procedural_quest_log.get_status(boss_quest)

	# assert
	assert_eq(QuestLog.Status.COMPLETED, status)


func test_one_shot_quest_has_no_progress_bar():
	# assert
	assert_false(quest_log.has_progress_bar(_quest("lighter")))


func test_generated_boss_quest_shows_german_name_hint_and_level_bonus():
	# arrange
	var boss := _create_boss("Goblin-Hauptmann", 5)
	var achievement_id := AchievementManager.register_generated_boss(5, 3, boss)
	var quest := _quest(achievement_id)
	var quest_row: QuestRow = add_child_autofree(QUEST_ROW_SCENE.instantiate())

	# act
	quest_row.setup(quest, false, quest_log.get_progress(quest))

	# assert
	assert_eq("Besiege Goblin-Hauptmann (+900 Punkte)", quest_row.title_label.text)
	assert_eq("Finde und besiege Goblin-Hauptmann auf Ebene 5.", quest_row.hint_label.text)
	assert_false(quest_log.has_progress_bar(quest))


func test_completed_boss_quest_accumulates_and_remains_completed_after_revisit():
	# arrange
	var first_boss := _create_boss("Goblin-Hauptmann", 5)
	var first_id := AchievementManager.register_generated_boss(5, 3, first_boss)
	AchievementManager.track_enemy_defeat(first_boss)
	var second_boss := _create_boss("Goblin-Fürst", 7)
	var second_id := AchievementManager.register_generated_boss(7, 6, second_boss)
	AchievementManager.register_generated_boss(5, 3, _create_boss("Goblin-Hauptmann", 5))

	# act
	var accumulated_quests := quest_log.get_quests()

	# assert
	assert_eq(9, accumulated_quests.size())
	assert_eq(QuestLog.Status.COMPLETED, quest_log.get_status(_quest(first_id)))
	assert_eq(QuestLog.Status.OPEN, quest_log.get_status(_quest(second_id)))


func _quest(id: String) -> Quest:
	for quest in quest_log.get_quests():
		if quest.id == id:
			return quest
	fail_test("No quest with id '%s'" % id)
	return null


func _quest_in_log(log: QuestLog, id: String) -> Quest:
	for quest in log.quests:
		if quest.id == id:
			return quest
	fail_test("No quest with id '%s'" % id)
	return null


func _create_good(id: String) -> GoodResource:
	var resource := GoodResource.new()
	resource.id = id
	resource.name = id
	return resource


func _create_boss(display_name: String, level: int) -> Enemy:
	var enemy = autofree(Enemy.new())
	enemy.stats = EnemyStats.new()
	enemy.stats.name = display_name
	enemy.stats.level = level
	enemy.stats.category = EnemyStats.Category.BOSS
	return enemy
