extends GutTest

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


func _quest(id: String) -> Quest:
	for quest in quest_log.quests:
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
