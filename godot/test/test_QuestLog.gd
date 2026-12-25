extends GutTest

const QUEST_ROW_SCENE = preload("res://quests/quest_row.tscn")

var quest_log: QuestLog = null


class SingleBossDungeonGenerator:
	extends DungeonGenerator

	func generate_dungeon(_catalog: Array[PackedScene] = EnemyGenerator.ENEMY_CATALOG) -> Dungeon:
		var catalog: Array[PackedScene] = [EnemyGenerator.GOBLIN_BOSS_5_SCENE]
		return super.generate_dungeon(catalog)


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
	GameSession.start_procedural_run()

	# act
	var procedural_quest_log = QuestLog.new()

	# assert
	var floor_count := GameSession.procedural_game_session.dungeon.get_floor_count()
	var boss_count := AchievementManager.generated_boss_quests.size()
	assert_eq(floor_count, procedural_quest_log.quests.size())
	assert_eq(floor_count + boss_count, procedural_quest_log.get_quests().size())
	assert_eq("procedural_floor_clear_1", procedural_quest_log.quests[0].id)
	assert_eq("Ebene 1 säubern", procedural_quest_log.quests[0].title)
	assert_eq("Besiege alle Gegner auf Ebene %d." % floor_count, procedural_quest_log.quests[floor_count - 1].hint)


func test_quest_count_follows_a_different_dungeon_plan():
	# arrange
	var original_generator := GameSession.procedural_game_session.dungeon_generator
	GameSession.procedural_game_session.dungeon_generator = SingleBossDungeonGenerator.new()
	GameSession.start_procedural_run()
	GameSession.procedural_game_session.dungeon_generator = original_generator

	# act
	var procedural_quest_log := QuestLog.new()

	# assert
	assert_eq(5, procedural_quest_log.quests.size())
	assert_eq(6, procedural_quest_log.get_quests().size())


func test_unvisited_floor_remains_open_without_a_progress_count():
	# arrange
	GameSession.start_procedural_run()
	var procedural_quest_log := QuestLog.new()
	var floor_quest := _quest_in_log(procedural_quest_log, "procedural_floor_clear_2")

	# act
	var status := procedural_quest_log.get_status(floor_quest)

	# assert
	assert_eq(QuestLog.Status.OPEN, status)
	assert_eq(Vector2i(0, -1), procedural_quest_log.get_progress(floor_quest))
	assert_false(procedural_quest_log.has_progress_bar(floor_quest))


func test_generated_empty_floor_is_completed():
	# arrange
	GameSession.start_procedural_run()
	GameSession.procedural_game_session.dungeon.record_floor_enemy_count(2, 0)
	var procedural_quest_log := QuestLog.new()
	var floor_quest := _quest_in_log(procedural_quest_log, "procedural_floor_clear_2")

	# act
	var status := procedural_quest_log.get_status(floor_quest)

	# assert
	assert_eq(QuestLog.Status.COMPLETED, status)
	assert_eq(Vector2i.ZERO, procedural_quest_log.get_progress(floor_quest))


func test_procedural_floor_clear_status_uses_current_floor_progress():
	# arrange
	GameSession.start_procedural_run()
	GameSession.procedural_game_session.dungeon.record_floor_enemy_count(1, 2)
	GameSession.mark_procedural_enemy_cleared(1, 0)
	GameSession.set_procedural_level(2)
	var procedural_quest_log = QuestLog.new()
	var floor_quest = _quest_in_log(procedural_quest_log, "procedural_floor_clear_1")

	# act
	var status = procedural_quest_log.get_status(floor_quest)

	# assert
	assert_eq(QuestLog.Status.OPEN, status)
	assert_eq(Vector2i(1, 2), procedural_quest_log.get_progress(floor_quest))


func test_procedural_floor_clear_ignores_enemies_cleared_on_other_floors():
	# arrange
	GameSession.start_procedural_run()
	GameSession.procedural_game_session.dungeon.record_floor_enemy_count(1, 1)
	GameSession.mark_procedural_enemy_cleared(2, 0)
	var procedural_quest_log = QuestLog.new()
	var floor_quest = _quest_in_log(procedural_quest_log, "procedural_floor_clear_1")

	# act
	var status = procedural_quest_log.get_status(floor_quest)

	# assert
	assert_eq(QuestLog.Status.OPEN, status)
	assert_eq(Vector2i(0, 1), procedural_quest_log.get_progress(floor_quest))


func test_procedural_floor_clear_completes_when_all_current_floor_enemies_are_cleared():
	# arrange
	GameSession.start_procedural_run()
	GameSession.procedural_game_session.dungeon.record_floor_enemy_count(1, 2)
	GameSession.mark_procedural_enemy_cleared(1, 0)
	GameSession.mark_procedural_enemy_cleared(1, 1)
	GameSession.set_procedural_level(2)
	var procedural_quest_log = QuestLog.new()
	var floor_quest = _quest_in_log(procedural_quest_log, "procedural_floor_clear_1")

	# act
	var status = procedural_quest_log.get_status(floor_quest)

	# assert
	assert_eq(QuestLog.Status.COMPLETED, status)
	assert_eq(Vector2i(2, 2), procedural_quest_log.get_progress(floor_quest))


func test_new_run_does_not_inherit_floor_progress():
	# arrange
	GameSession.start_procedural_run()
	GameSession.procedural_game_session.dungeon.record_floor_enemy_count(1, 1)
	GameSession.mark_procedural_enemy_cleared(1, 0)

	# act
	GameSession.start_procedural_run()

	# assert
	var procedural_quest_log := QuestLog.new()
	var floor_quest := _quest_in_log(procedural_quest_log, "procedural_floor_clear_1")
	assert_eq(QuestLog.Status.OPEN, procedural_quest_log.get_status(floor_quest))
	assert_eq(Vector2i(0, -1), procedural_quest_log.get_progress(floor_quest))


func test_one_shot_quest_has_no_progress_bar():
	# assert
	assert_false(quest_log.has_progress_bar(_quest("lighter")))


func test_generated_boss_quest_shows_german_name_hint_and_level_bonus():
	# arrange
	GameSession.start_procedural_run()
	AchievementManager.reset()
	quest_log = QuestLog.new()
	var boss := _create_boss("Goblin-Hauptmann", 5)
	var achievement_id := AchievementManager.register_planned_boss(5, boss.stats)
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
	GameSession.start_procedural_run()
	AchievementManager.reset()
	quest_log = QuestLog.new()
	var first_boss := _create_boss("Goblin-Hauptmann", 5)
	var first_id := AchievementManager.register_planned_boss(5, first_boss.stats)
	AchievementManager.link_generated_boss(5, first_boss)
	AchievementManager.track_enemy_defeat(first_boss)
	var second_boss := _create_boss("Goblin-Fürst", 7)
	var second_id := AchievementManager.register_planned_boss(7, second_boss.stats)
	AchievementManager.link_generated_boss(5, _create_boss("Goblin-Hauptmann", 5))

	# act
	var accumulated_quests := quest_log.get_quests()

	# assert
	assert_eq(GameSession.procedural_game_session.dungeon.get_floor_count() + 2, accumulated_quests.size())
	assert_eq(QuestLog.Status.COMPLETED, quest_log.get_status(_quest(first_id)))
	assert_eq(QuestLog.Status.OPEN, quest_log.get_status(_quest(second_id)))


func _quest(id: String) -> Quest:
	for quest in quest_log.get_quests():
		if quest.id == id:
			return quest
	fail_test("No quest with id '%s'" % id)
	return null


func _quest_in_log(target_log: QuestLog, id: String) -> Quest:
	for quest in target_log.quests:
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
