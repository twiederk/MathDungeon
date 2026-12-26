extends GutTest

const QUEST_ROW_SCENE = preload("res://quests/quest_row.tscn")

var quest_log: QuestLog = null


class SingleBossDungeonGenerator:
	extends DungeonGenerator

	func generate_dungeon(
		_catalog: Array[PackedScene] = EnemyGenerator.ENEMY_CATALOG,
		dungeon_id: String = ""
	) -> Dungeon:
		var catalog: Array[PackedScene] = [EnemyGenerator.GOBLIN_BOSS_5_SCENE]
		return super.generate_dungeon(catalog, dungeon_id)


func before_each():
	quest_log = QuestLog.new()


func after_each():
	AchievementManager.reset()
	GameSession.reset()
	CharacterManager.current.inventory.goods.clear()



func test_classic_run_has_no_quests():
	# arrange
	GameSession.run_type = GameSession.RunType.CLASSIC

	# act
	var classic_quest_log := QuestLog.new()

	# assert
	assert_true(classic_quest_log.get_quests().is_empty())


func test_procedural_quest_log_excludes_classic_quests():
	# arrange
	_start_goblin_run()

	# act
	var procedural_quest_log = QuestLog.new()

	# assert
	var floor_count := GameSession.procedural_game_session.dungeon.get_floor_count()
	var boss_count := _boss_quest_ids(procedural_quest_log.get_quests()).size()
	assert_eq(floor_count, procedural_quest_log.quests.size())
	assert_eq(floor_count + boss_count, procedural_quest_log.get_quests().size())
	assert_eq("procedural_floor_clear_1", procedural_quest_log.quests[0].id)
	assert_eq("Ebene 1 säubern", procedural_quest_log.quests[0].title)
	assert_eq("Besiege alle Gegner auf Ebene %d." % floor_count, procedural_quest_log.quests[floor_count - 1].hint)


func test_quest_count_follows_a_different_dungeon_plan():
	# arrange
	var original_generator := GameSession.procedural_game_session.dungeon_generator
	GameSession.procedural_game_session.dungeon_generator = SingleBossDungeonGenerator.new()
	_start_goblin_run()
	GameSession.procedural_game_session.dungeon_generator = original_generator

	# act
	var procedural_quest_log := QuestLog.new()

	# assert
	assert_eq(5, procedural_quest_log.quests.size())
	assert_eq(6, procedural_quest_log.get_quests().size())


func test_switching_dungeons_filters_and_restores_quests_and_progress():
	# arrange
	_start_goblin_run()
	var session := GameSession.procedural_game_session
	var goblin_dungeon: Dungeon = session.dungeons[0]
	var slime_dungeon: Dungeon = session.dungeons[1]
	goblin_dungeon.record_floor_enemy_count(1, 2)
	goblin_dungeon.mark_enemy_cleared(1, 0)
	slime_dungeon.record_floor_enemy_count(1, 3)
	slime_dungeon.mark_enemy_cleared(1, 1)
	var goblin_boss := _create_boss("Goblin-Anführer", 3)
	AchievementManager.link_generated_boss(ProceduralGameSession.GOBLIN_DUNGEON_ID, 3, goblin_boss)
	AchievementManager.track_enemy_defeat(goblin_boss)

	# act
	var snapshots := _switch_and_capture_dungeon_quests(session)

	# assert
	assert_eq(
		["generated_boss_goblin_3", "generated_boss_goblin_5", "generated_boss_goblin_7"],
		snapshots["goblin_boss_ids"]
	)
	assert_eq(["generated_boss_slime_3"], snapshots["slime_boss_ids"])
	assert_eq(Vector2i(1, 2), snapshots["goblin_floor_progress"])
	assert_eq(Vector2i(1, 3), snapshots["slime_floor_progress"])
	assert_eq(QuestLog.Status.COMPLETED, snapshots["goblin_boss_status"])
	assert_eq(QuestLog.Status.OPEN, snapshots["slime_boss_status"])
	assert_eq(QuestLog.Status.COMPLETED, snapshots["restored_goblin_boss_status"])
	assert_eq(Vector2i(1, 2), snapshots["restored_goblin_floor_progress"])


func test_unvisited_floor_remains_open_without_a_progress_count():
	# arrange
	_start_goblin_run()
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
	_start_goblin_run()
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
	_start_goblin_run()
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
	_start_goblin_run()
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
	_start_goblin_run()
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
	_start_goblin_run()
	GameSession.procedural_game_session.dungeon.record_floor_enemy_count(1, 1)
	GameSession.mark_procedural_enemy_cleared(1, 0)

	# act
	var started := GameSession.start_procedural_run()

	# assert
	assert_true(started)
	assert_null(GameSession.procedural_game_session.dungeon)
	assert_false(GameSession.procedural_game_session.dungeons[0].is_enemy_cleared(1, 0))


func test_generated_boss_quest_shows_german_name_hint_and_level_bonus():
	# arrange
	_start_goblin_run()
	AchievementManager.reset()
	quest_log = QuestLog.new()
	var boss := _create_boss("Goblin-Hauptmann", 5)
	var achievement_id := AchievementManager.register_planned_boss(
		GameSession.procedural_game_session.dungeon.dungeon_id,
		5,
		boss.stats
	)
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
	_start_goblin_run()
	AchievementManager.reset()
	quest_log = QuestLog.new()
	var first_boss := _create_boss("Goblin-Hauptmann", 5)
	var dungeon_id := GameSession.procedural_game_session.dungeon.dungeon_id
	var first_id := AchievementManager.register_planned_boss(dungeon_id, 5, first_boss.stats)
	AchievementManager.link_generated_boss(dungeon_id, 5, first_boss)
	AchievementManager.track_enemy_defeat(first_boss)
	var second_boss := _create_boss("Goblin-Fürst", 7)
	var second_id := AchievementManager.register_planned_boss(dungeon_id, 7, second_boss.stats)
	AchievementManager.link_generated_boss(dungeon_id, 5, _create_boss("Goblin-Hauptmann", 5))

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
	for quest in target_log.get_quests():
		if quest.id == id:
			return quest
	fail_test("No quest with id '%s'" % id)
	return null


func _boss_quest_ids(target_quests: Array[Quest]) -> Array[String]:
	var ids: Array[String] = []
	for quest in target_quests:
		if quest.achievement_id.begins_with("generated_boss_"):
			ids.append(quest.achievement_id)
	return ids


func _switch_and_capture_dungeon_quests(session: ProceduralGameSession) -> Dictionary:
	var goblin_dungeon: Dungeon = session.dungeons[0]
	var slime_dungeon: Dungeon = session.dungeons[1]
	session.select_dungeon(goblin_dungeon.dungeon_id)
	var goblin_log := QuestLog.new()
	var goblin_boss_status := goblin_log.get_status(
		_quest_in_log(goblin_log, "generated_boss_goblin_3")
	)
	var goblin_boss_ids := _boss_quest_ids(goblin_log.get_quests())
	var goblin_floor_progress := goblin_log.get_progress(
		_quest_in_log(goblin_log, "procedural_floor_clear_1")
	)
	session.select_dungeon(slime_dungeon.dungeon_id)
	var slime_log := QuestLog.new()
	var slime_boss_status := slime_log.get_status(
		_quest_in_log(slime_log, "generated_boss_slime_3")
	)
	var slime_boss_ids := _boss_quest_ids(slime_log.get_quests())
	var slime_floor_progress := slime_log.get_progress(
		_quest_in_log(slime_log, "procedural_floor_clear_1")
	)
	session.select_dungeon(goblin_dungeon.dungeon_id)
	var restored_log := QuestLog.new()
	return {
		"goblin_boss_ids": goblin_boss_ids,
		"slime_boss_ids": slime_boss_ids,
		"goblin_floor_progress": goblin_floor_progress,
		"slime_floor_progress": slime_floor_progress,
		"goblin_boss_status": goblin_boss_status,
		"slime_boss_status": slime_boss_status,
		"restored_goblin_boss_status": restored_log.get_status(
			_quest_in_log(restored_log, "generated_boss_goblin_3")
		),
		"restored_goblin_floor_progress": restored_log.get_progress(
			_quest_in_log(restored_log, "procedural_floor_clear_1")
		)
	}


func _create_boss(display_name: String, level: int) -> Enemy:
	var enemy = autofree(Enemy.new())
	enemy.stats = EnemyStats.new()
	enemy.stats.name = display_name
	enemy.stats.level = level
	enemy.stats.category = EnemyStats.Category.BOSS
	return enemy


func _start_goblin_run() -> void:
	GameSession.start_procedural_run()
	GameSession.select_procedural_dungeon(ProceduralGameSession.GOBLIN_DUNGEON_ID)
