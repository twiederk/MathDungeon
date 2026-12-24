extends GutTest


func test_dungeon_plan_contains_each_floor_without_generating_world_content():
	# arrange
	var generator := DungeonGenerator.new()
	var quest_count := AchievementManager.generated_boss_quests.size()
	var root_children := get_tree().root.get_child_count()

	# act
	var dungeon := generator.generate_dungeon()

	# assert
	assert_eq(dungeon.get_floor_count(), 7)
	for index in range(1, 8):
		var config := dungeon.get_floor_config(index)
		assert_eq(config.level, index)
		assert_ne(config.seed_value, 0)
	assert_eq(dungeon.get_floor_config(1).size, Vector2i(39, 22))
	assert_eq(dungeon.get_floor_config(5).size, Vector2i(49, 32))
	assert_eq(dungeon.get_floor_config(5).splits, 4)
	assert_eq(AchievementManager.generated_boss_quests.size(), quest_count)
	assert_eq(get_tree().root.get_child_count(), root_children)


func test_dungeon_plan_returns_independent_floor_configurations():
	# arrange
	var generator := DungeonGenerator.new()
	var dungeon := generator.generate_dungeon()
	var first := dungeon.get_floor_config(1)
	var original_seed := first.seed_value
	first.seed_value = 0
	first.size = Vector2i.ZERO

	# act
	var stored := dungeon.get_floor_config(1)

	# assert
	assert_eq(stored.seed_value, original_seed)
	assert_eq(stored.size, Vector2i(39, 22))


func test_dungeon_plan_depth_follows_the_boss_catalog():
	# arrange
	var generator := DungeonGenerator.new()
	var catalog: Array[PackedScene] = [EnemyGenerator.GOBLIN_BOSS_5_SCENE]

	# act
	var dungeon := generator.generate_dungeon(catalog)

	# assert
	assert_eq(dungeon.get_floor_count(), 5)
	assert_eq(dungeon.get_floor_config(5).level, 5)


func test_dungeon_plan_rejects_a_catalog_without_bosses():
	# arrange
	var generator := DungeonGenerator.new()
	var catalog: Array[PackedScene] = []

	# act
	var dungeon := generator.generate_dungeon(catalog)

	# assert
	assert_null(dungeon)
	assert_push_error("Enemy catalog contains no BOSS enemies.")
