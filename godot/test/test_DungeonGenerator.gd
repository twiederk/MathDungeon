extends GutTest

var dungeon_generator: DungeonGenerator = null
var dungeon = null


func before_each():
	dungeon_generator = DungeonGenerator.new()


func test_room_type_defaults_to_normal():
	# arrange
	var room := Room.new(Vector2i.ZERO, Vector2i.ONE)

	# act
	var room_type = room.type

	# assert
	assert_eq(room_type, Room.Type.NORMAL)


func test_dungeon_without_assigned_down_stairs_uses_sentinel():
	# arrange
	var dungeon := Dungeon.new(null, Vector2i.ZERO, Vector2i.ONE, [], [], [], [])

	# act
	var has_stairs := dungeon.has_stairs_down()

	# assert
	assert_eq(dungeon.stairs_down_position, Dungeon.NO_STAIRS)
	assert_false(has_stairs)


func test_dungeon_with_assigned_down_stairs_reports_presence():
	# arrange
	var dungeon := Dungeon.new(null, Vector2i.ZERO, Vector2i.ONE, [], [], [], [])
	dungeon.stairs_down_position = Vector2i(12, 8)

	# act
	var has_stairs := dungeon.has_stairs_down()

	# assert
	assert_true(has_stairs)


func test_select_prepared_room_uses_largest_hard_room_and_original_order():
	# arrange
	var rooms: Array[Room] = []
	for index in range(12):
		rooms.append(Room.new(Vector2i(index * 20, 0), Vector2i(3, 3)))
	rooms[1].size = Vector2i(20, 20)
	rooms[8].size = Vector2i(20, 20)
	rooms[9].size = Vector2i(5, 5)
	rooms[10].size = Vector2i(6, 6)
	rooms[11].size = Vector2i(20, 20)

	# act
	var selected := dungeon_generator.enemy_generator._select_prepared_room(rooms, 3)

	# assert
	assert_eq(selected, rooms[10])


func test_select_prepared_room_breaks_area_ties_by_original_order():
	# arrange
	var rooms: Array[Room] = []
	for index in range(12):
		rooms.append(Room.new(Vector2i(index * 10, 0), Vector2i(4, 4)))

	# act
	var selected := dungeon_generator.enemy_generator._select_prepared_room(rooms, 3)

	# assert
	assert_eq(selected, rooms[9])


func test_select_prepared_room_ignores_other_floors():
	# arrange
	var rooms: Array[Room] = [Room.new(Vector2i.ZERO, Vector2i(3, 3))]

	# act
	var selected := dungeon_generator.enemy_generator._select_prepared_room(rooms, 2)

	# assert
	assert_null(selected)


func test_select_prepared_room_reports_missing_usable_room(parameters = use_parameters([
	[3, "Goblin-König"],
	[5, "Goblin-Hauptmann"]
])):
	# arrange
	var rooms: Array[Room] = []
	for index in range(8):
		rooms.append(Room.new(Vector2i(index * 2, 0), Vector2i.ONE))

	# act
	var selected := dungeon_generator.enemy_generator._select_prepared_room(rooms, parameters[0])

	# assert
	assert_null(selected)
	assert_push_error("No usable HARD-tier room for %s on dungeon floor %d." % [parameters[1], parameters[0]])


func test_king_is_placed_at_center_even_when_center_is_an_entrance():
	# arrange
	var room := Room.new(Vector2i(10, 10), Vector2i(4, 4))
	room.entrances.append(room.get_center())

	# act
	var king := dungeon_generator.enemy_generator._create_boss(
		EnemyGenerator.GOBLIN_BOSS_3_SCENE,
		room
	)

	# assert
	assert_eq(king.position, Vector2(room.get_center()))
	king.free()


func test_floor_three_reserves_room_for_one_king():
	# arrange
	var config := LevelConfig.new(4711, Vector2i(44, 27), 3, 3)

	# act
	var generated := dungeon_generator.generate_dungeon(config)

	# assert
	var rooms := generated.root_node.get_leaves()
	var reserved := dungeon_generator.enemy_generator._select_prepared_room(rooms, 3)
	assert_eq(rooms[0].type, Room.Type.STAIRS)
	assert_eq(rooms[rooms.size() - 1].type, Room.Type.STAIRS)
	assert_eq(reserved.type, Room.Type.BOSS)
	var king_count := 0
	for enemy in generated.enemies:
		if enemy.scene_file_path == EnemyGenerator.GOBLIN_BOSS_3_SCENE.resource_path:
			king_count += 1
			assert_eq(enemy.position, Vector2(reserved.get_center()))
		else:
			assert_false(reserved.get_room_rect().has_point(Vector2i(enemy.position)))
	for item in generated.items:
		assert_false(reserved.get_room_rect().has_point(Vector2i(item.position)))
	assert_eq(king_count, 1)
	assert_has(EnemyGenerator.ENEMY_CATALOG, EnemyGenerator.GOBLIN_GLADIATOR_SCENE)
	assert_has(EnemyGenerator.ENEMY_CATALOG, EnemyGenerator.GOBLIN_BOSS_3_SCENE)
	assert_does_not_have(
		dungeon_generator.enemy_generator._get_enemy_pool(3, Generator.Tier.HARD),
		EnemyGenerator.GOBLIN_BOSS_3_SCENE
	)
	_free_generated_content(generated)


func test_boss_is_placed_in_its_reserved_room_on_each_boss_floor(parameters = use_parameters([
	[3, "goblin_boss_3", false],
	[5, "goblin_boss_5", false],
	[7, "goblin_boss_7", true]
])):
	# arrange
	var dungeon_level: int = parameters[0]
	var expected_scene_name: String = parameters[1]
	var is_final_floor: bool = parameters[2]
	var config := LevelConfig.new(4711, Vector2i(44, 27), 3, dungeon_level)

	# act
	var generated := dungeon_generator.generate_dungeon(config)

	# assert
	var rooms := generated.root_node.get_leaves()
	var boss_room := rooms[rooms.size() - 1] if is_final_floor else (
		dungeon_generator.enemy_generator._select_prepared_room(rooms, dungeon_level)
	)
	assert_eq(boss_room.type, Room.Type.BOSS)
	var boss_count := 0
	for enemy in generated.enemies:
		if enemy.stats.category == EnemyStats.Category.BOSS:
			boss_count += 1
			assert_eq(enemy.scene_file_path.get_file().get_basename(), expected_scene_name)
			assert_eq(enemy.position, Vector2(boss_room.get_center()))
		else:
			assert_false(boss_room.get_room_rect().has_point(Vector2i(enemy.position)))
	for item in generated.items:
		assert_false(boss_room.get_room_rect().has_point(Vector2i(item.position)))
	assert_eq(boss_count, 1)
	if is_final_floor:
		assert_eq(boss_room, rooms[rooms.size() - 1])
	_free_generated_content(generated)


func test_final_boss_floor_has_no_down_stairs():
	# arrange
	var config := LevelConfig.new(4711, Vector2i(44, 27), 3, 7)

	# act
	var generated := dungeon_generator.generate_dungeon(config)

	# assert
	var rooms := generated.root_node.get_leaves()
	var final_room := rooms[rooms.size() - 1]
	assert_eq(generated.stairs_down_position, Dungeon.NO_STAIRS)
	assert_false(generated.has_stairs_down())
	assert_eq(final_room.type, Room.Type.BOSS)
	var final_boss := generated.enemies[generated.enemies.size() - 1]
	assert_eq(final_boss.stats.category, EnemyStats.Category.BOSS)
	assert_eq(final_boss.scene_file_path, EnemyGenerator.GOBLIN_BOSS_7_SCENE.resource_path)
	assert_eq(final_boss.position, Vector2(generated.end_position))
	_free_generated_content(generated)


func test_special_room_types_are_excluded_from_both_random_generators():
	# arrange
	var root := Branch.new(Vector2i.ZERO, Vector2i(44, 27))
	var paths: Array[Dictionary] = []
	seed(4711)
	root.split(3, paths)
	var rooms := root.get_leaves()
	rooms[0].type = Room.Type.STAIRS
	rooms[rooms.size() - 1].type = Room.Type.STAIRS
	var reserved := dungeon_generator.enemy_generator._select_prepared_room(rooms, 3)
	reserved.type = Room.Type.BOSS
	var special_rooms: Array[Room] = [rooms[0], reserved, rooms[rooms.size() - 1]]
	var enemies_in_special_room := false
	var items_in_special_room := false
	var generated_enemies: Array[Enemy] = []
	var generated_items: Array[ItemScene] = []
	for test_seed in range(1, 21):
		seed(test_seed)
		var enemies := dungeon_generator._place_enemies(root, 3)
		for enemy in enemies:
			generated_enemies.append(enemy)
			if enemy.scene_file_path == EnemyGenerator.GOBLIN_BOSS_3_SCENE.resource_path:
				continue
			for room in special_rooms:
				enemies_in_special_room = enemies_in_special_room or room.get_room_rect().has_point(Vector2i(enemy.position))
		seed(test_seed)
		var items := dungeon_generator._place_items(root, 3)
		for item in items:
			generated_items.append(item)
			for room in special_rooms:
				items_in_special_room = items_in_special_room or room.get_room_rect().has_point(Vector2i(item.position))

	# act
	var special_placement_flags := [enemies_in_special_room, items_in_special_room]

	# assert
	assert_false(special_placement_flags[0])
	assert_false(special_placement_flags[1])
	assert_true(generated_enemies.size() > 0, "Normal rooms should remain eligible for enemies")
	assert_true(generated_items.size() > 0, "Normal rooms should remain eligible for items")
	for content in generated_enemies:
		content.free()
	for content in generated_items:
		content.free()


func test_no_boss_is_generated_on_non_boss_floors(parameters = use_parameters([2, 4, 6])):
	# arrange
	var config := LevelConfig.new(4711, Vector2i(44, 27), 3, parameters)

	# act
	var generated := dungeon_generator.generate_dungeon(config)

	# assert
	for enemy in generated.enemies:
		assert_ne(enemy.stats.category, EnemyStats.Category.BOSS)
	_free_generated_content(generated)


func test_generate():
	
	# act
	dungeon = dungeon_generator.generate_dungeon(_make_level_config(Vector2i(20, 20), 3, 0))
	
	# assert
	assert_not_null(dungeon.root_node, "Dungeon root node should not be null")
	
	# tear down
	for item in dungeon.items:
		item.free()
		
	for enemy in dungeon.enemies:
		enemy.free()


func test_generate_configures_stairs_at_dungeon_endpoints():
	# act
	var generated_dungeon = dungeon_generator.generate_dungeon(_make_level_config(Vector2i(20, 20), 3, 0))

	# assert
	assert_eq(generated_dungeon.stairs_up_position, generated_dungeon.start_position)
	assert_eq(generated_dungeon.stairs_down_position, generated_dungeon.end_position)
	assert_does_not_have(generated_dungeon.floor_arr, Vector2i(0, 1))
	assert_has(generated_dungeon.wall_arr, Vector2i(0, 1))

	# tear down
	for item in generated_dungeon.items:
		item.free()
	for enemy in generated_dungeon.enemies:
		enemy.free()


func test_progression_sizes_generate_usable_stairs(parameters = use_parameters([
	[Vector2i(40, 23), 3],
	[Vector2i(60, 40), 4],
	[Vector2i(100, 80), 5],
	[Vector2i(120, 120), 5]
])):
	# arrange
	var level_size = parameters[0]
	var splits = parameters[1]
	var expected_leaf_count = int(pow(2, splits + 1))

	# act
	var generated_dungeon = dungeon_generator.generate_dungeon(_make_level_config(level_size, splits, 4711))

	# assert
	var leaves = generated_dungeon.root_node.get_leaves()
	assert_eq(generated_dungeon.root_node.size, level_size)
	assert_eq(leaves.size(), expected_leaf_count)
	assert_eq(leaves[0].type, Room.Type.STAIRS)
	assert_eq(leaves[leaves.size() - 1].type, Room.Type.STAIRS)
	for room in leaves:
		assert_true(room is Room)
	assert_ne(generated_dungeon.stairs_up_position, generated_dungeon.stairs_down_position)
	assert_has(generated_dungeon.floor_arr, generated_dungeon.stairs_up_position)
	assert_has(generated_dungeon.floor_arr, generated_dungeon.stairs_down_position)

	# tear down
	_free_generated_content(generated_dungeon)


func test_progression_regeneration_is_deterministic(parameters = use_parameters([1, 3, 5, 7])):
	# arrange
	var config := LevelConfig.new(4711, Vector2i(40, 23), 3, parameters)
	var first_dungeon = dungeon_generator.generate_dungeon(config)

	# act
	var revisited_dungeon = dungeon_generator.generate_dungeon(config)

	# assert
	assert_eq(revisited_dungeon.floor_arr, first_dungeon.floor_arr)
	assert_eq(revisited_dungeon.wall_arr, first_dungeon.wall_arr)
	assert_eq(revisited_dungeon.stairs_up_position, first_dungeon.stairs_up_position)
	assert_eq(revisited_dungeon.stairs_down_position, first_dungeon.stairs_down_position)
	assert_eq(_content_signature(revisited_dungeon.enemies), _content_signature(first_dungeon.enemies))
	assert_eq(_content_signature(revisited_dungeon.items), _content_signature(first_dungeon.items))

	# tear down
	_free_generated_content(first_dungeon)
	_free_generated_content(revisited_dungeon)


func test_boss_floor_regeneration_preserves_generated_content_order(parameters = use_parameters([3, 5, 7])):
	# arrange
	var config := LevelConfig.new(4711, Vector2i(44, 27), 3, parameters)
	var first := dungeon_generator.generate_dungeon(config)

	# act
	var revisited := dungeon_generator.generate_dungeon(config)

	# assert
	assert_eq(revisited.floor_arr, first.floor_arr)
	assert_eq(_content_signature(revisited.enemies), _content_signature(first.enemies))
	assert_eq(_content_signature(revisited.items), _content_signature(first.items))
	_free_generated_content(first)
	_free_generated_content(revisited)


func test_seeded_floors_use_matching_goblin_sprites_and_tiers(parameters = use_parameters([
	[1, "", 0],
	[3, "goblin_boss_3", 1],
	[5, "goblin_boss_5", 1],
	[6, "", 0],
	[7, "goblin_boss_7", 1]
])):
	# arrange
	var dungeon_level: int = parameters[0]
	var expected_boss_name: String = parameters[1]
	var expected_boss_count: int = parameters[2]
	var config := LevelConfig.new(4711, Vector2i(60, 40), 4, dungeon_level)

	# act
	var generated := dungeon_generator.generate_dungeon(config)

	# assert
	var rooms := generated.root_node.get_leaves()
	var boss_room: Room = null
	if expected_boss_count > 0:
		boss_room = rooms[rooms.size() - 1] if dungeon_level == 7 else (
			dungeon_generator.enemy_generator._select_prepared_room(rooms, dungeon_level)
		)
	var boss_count := 0
	assert_gt(generated.enemies.size(), 0)
	for enemy: Enemy in generated.enemies:
		var scene_name := enemy.scene_file_path.get_file().get_basename()
		var sprite := enemy.get_node("Sprite2D") as AnimatedSprite2D
		var frame := sprite.sprite_frames.get_frame_texture("idle", 0) as AtlasTexture
		assert_eq(frame.atlas.resource_path, "res://procedural/enemies/goblins/" + scene_name + ".png")
		if enemy.stats.category == EnemyStats.Category.BOSS:
			boss_count += 1
			assert_eq(scene_name, expected_boss_name)
			assert_eq(enemy.position, Vector2(boss_room.get_center()))
			if enemy.scene_file_path == EnemyGenerator.GOBLIN_BOSS_3_SCENE.resource_path:
				assert_eq(enemy.stats.loot_drops[0].item_scene.resource_path, "res://procedural/items/weapon_sword.tscn")
				assert_eq(enemy.stats.loot_drops[0].probability, 1.0)
			continue
		var room_index := -1
		for index in range(rooms.size()):
			if rooms[index].get_room_rect().has_point(Vector2i(enemy.position)):
				room_index = index
				break
		assert_ne(room_index, -1)
		if room_index >= 0:
			var tier := dungeon_generator.enemy_generator._get_room_tier(float(room_index) / rooms.size())
			var pool := dungeon_generator.enemy_generator._get_enemy_pool(dungeon_level, tier)
			assert_has(pool, load(enemy.scene_file_path))
	assert_eq(boss_count, expected_boss_count)
	_free_generated_content(generated)


func _content_signature(nodes: Array) -> Array:
	var signature: Array = []
	for node in nodes:
		signature.append([node.scene_file_path, node.position])
	return signature


func _make_level_config(size: Vector2i, splits: int, seed_value: int) -> LevelConfig:
	return LevelConfig.new(seed_value, size, splits)


func _free_generated_content(generated_dungeon: Dungeon) -> void:
	for item in generated_dungeon.items:
		item.free()
	for enemy in generated_dungeon.enemies:
		enemy.free()


func test_room_footprint_matches_carved_floors():
	# arrange
	var room = Room.new(Vector2i(3, 5), Vector2i(3, 3))
	var expected: Array[Vector2i] = [Vector2i(4, 6), Vector2i(4, 7), Vector2i(5, 6), Vector2i(5, 7)]

	# act
	var floors = dungeon_generator._place_rooms(room)

	# assert
	assert_eq(floors, expected)
	assert_eq(room.get_room_rect(), Rect2i(4, 6, 2, 2))


func test_entrance_spawn_on_each_side(parameters = use_parameters([
	[Vector2i(10, 12), Vector2i(11, 12)],
	[Vector2i(14, 12), Vector2i(13, 12)],
	[Vector2i(12, 10), Vector2i(12, 11)],
	[Vector2i(12, 14), Vector2i(12, 13)]
])):
	# arrange
	var room = Room.new(Vector2i(10, 10), Vector2i(4, 4))
	var floors = dungeon_generator._place_rooms(room)
	floors.append(parameters[0])

	# act
	dungeon_generator._configure_room_entrances([room], floors)

	# assert
	var entrances = room.get_entrances()
	assert_eq(entrances.size(), 1)
	assert_eq(entrances[0], parameters[1])


func test_room_returns_multiple_distinct_entrances():
	# arrange
	var room = Room.new(Vector2i(10, 10), Vector2i(4, 4))
	var floors = dungeon_generator._place_rooms(room)
	floors.append(Vector2i(10, 11))
	floors.append(Vector2i(11, 10))
	floors.append(Vector2i(14, 12))
	var expected: Array[Vector2i] = [Vector2i(11, 11), Vector2i(13, 12)]

	# act
	dungeon_generator._configure_room_entrances([room], floors)

	# assert
	var entrances = room.get_entrances()
	assert_eq(entrances, expected)


func test_spawn_falls_back_to_room_center():
	# arrange
	var room = Room.new(Vector2i(10, 10), Vector2i(4, 4))

	# act
	var spawn_position = dungeon_generator.enemy_generator._find_spawn_position(room)

	# assert
	assert_eq(spawn_position, Vector2i(12, 12))


func test_room_tier_boundaries(parameters = use_parameters([
	[0.0, Generator.Tier.EASY],
	[Generator.EASY_TIER_END_PROGRESS, Generator.Tier.EASY],
	[0.5001, Generator.Tier.MEDIUM],
	[0.7499, Generator.Tier.MEDIUM],
	[Generator.HARD_TIER_START_PROGRESS, Generator.Tier.HARD],
	[1.0, Generator.Tier.HARD]
])):
	# arrange
	var generator := Generator.new()
	var room_progress = parameters[0]
	var expected_tier = parameters[1]

	# act
	var tier = generator._get_room_tier(room_progress)

	# assert
	assert_eq(tier, expected_tier)


func test_enemy_pools_follow_level_and_room_tier(parameters = use_parameters([
	[1, Generator.Tier.EASY, ["goblin_knife"]],
	[1, Generator.Tier.MEDIUM, ["goblin_knife"]],
	[1, Generator.Tier.HARD, ["goblin_knife", "goblin_dagger"]],
	[2, Generator.Tier.EASY, ["goblin_knife", "goblin_dagger"]],
	[2, Generator.Tier.MEDIUM, ["goblin_dagger"]],
	[2, Generator.Tier.HARD, ["goblin_dagger", "goblin_spear"]],
	[3, Generator.Tier.EASY, ["goblin_dagger", "goblin_spear"]],
	[3, Generator.Tier.MEDIUM, ["goblin_spear"]],
	[3, Generator.Tier.HARD, ["goblin_spear", "goblin_sword_plate_shield"]],
	[4, Generator.Tier.EASY, ["goblin_spear", "goblin_sword_plate_shield"]],
	[4, Generator.Tier.MEDIUM, ["goblin_sword_plate_shield"]],
	[4, Generator.Tier.HARD, ["goblin_sword_plate_shield", "goblin_sword_chain_mail"]],
	[5, Generator.Tier.EASY, ["goblin_sword_plate_shield", "goblin_sword_chain_mail"]],
	[5, Generator.Tier.MEDIUM, ["goblin_sword_chain_mail"]],
	[5, Generator.Tier.HARD, ["goblin_sword_chain_mail", "goblin_ice_sword_chain_mail"]],
	[6, Generator.Tier.EASY, ["goblin_sword_chain_mail", "goblin_ice_sword_chain_mail"]],
	[6, Generator.Tier.MEDIUM, ["goblin_ice_sword_chain_mail"]],
	[6, Generator.Tier.HARD, ["goblin_ice_sword_chain_mail", "goblin_mace_leather_shield"]],
	[7, Generator.Tier.EASY, ["goblin_ice_sword_chain_mail", "goblin_mace_leather_shield"]],
	[7, Generator.Tier.MEDIUM, ["goblin_mace_leather_shield"]],
	[7, Generator.Tier.HARD, ["goblin_mace_leather_shield"]],
	[1000, Generator.Tier.EASY, ["goblin_ice_sword_chain_mail", "goblin_mace_leather_shield"]],
	[1000, Generator.Tier.MEDIUM, ["goblin_mace_leather_shield"]],
	[1000, Generator.Tier.HARD, ["goblin_mace_leather_shield"]]
])):
	# arrange
	var dungeon_level = parameters[0]
	var tier = parameters[1]
	var expected_scenes = parameters[2]

	# act
	var actual_scenes = _scene_names(dungeon_generator.enemy_generator._get_enemy_pool(dungeon_level, tier))

	# assert
	assert_eq(actual_scenes, expected_scenes)


func test_highest_boss_level_uses_boss_catalog_stats():
	# arrange
	var catalog: Array[PackedScene] = [
		EnemyGenerator.GOBLIN_BOSS_3_SCENE,
		EnemyGenerator.GOBLIN_BOSS_5_SCENE,
		EnemyGenerator.GOBLIN_BOSS_7_SCENE
	]

	# act
	var actual_level := dungeon_generator.enemy_generator.get_highest_boss_level(catalog)

	# assert
	assert_eq(actual_level, 7)


func test_highest_boss_level_changes_with_the_catalog():
	# arrange
	var higher_boss := _make_enemy_scene(8, EnemyStats.Category.BOSS)
	var catalog: Array[PackedScene] = [higher_boss]

	# act
	var actual_level := dungeon_generator.enemy_generator.get_highest_boss_level(catalog)

	# assert
	assert_eq(actual_level, 8)


func test_missing_boss_catalog_reports_an_error():
	# arrange
	var catalog: Array[PackedScene] = []

	# act
	var actual_level := dungeon_generator.enemy_generator.get_highest_boss_level(catalog)

	# assert
	assert_eq(actual_level, 0)
	assert_push_error("Enemy catalog contains no BOSS enemies.")


func test_item_pools_follow_level_and_room_tier(parameters = use_parameters([
	[1, Generator.Tier.EASY, ["weapon_knife", "healing_potion"]],
	[1, Generator.Tier.MEDIUM, ["weapon_knife", "healing_potion"]],
	[1, Generator.Tier.HARD, ["armor_leather", "weapon_knife", "weapon_dagger", "healing_potion"]],
	[2, Generator.Tier.EASY, ["armor_leather", "weapon_knife", "weapon_dagger", "healing_potion"]],
	[2, Generator.Tier.MEDIUM, ["armor_leather", "weapon_dagger", "healing_potion"]],
	[2, Generator.Tier.HARD, ["armor_leather", "weapon_dagger", "healing_potion"]],
	[3, Generator.Tier.EASY, ["armor_leather", "weapon_dagger", "healing_potion"]],
	[5, Generator.Tier.EASY, ["armor_padded", "weapon_sword", "healing_potion"]],
	[5, Generator.Tier.MEDIUM, ["healing_potion"]],
	[5, Generator.Tier.HARD, ["armor_chain", "weapon_ice_sword", "healing_potion"]],
	[6, Generator.Tier.EASY, ["armor_chain", "weapon_ice_sword", "healing_potion"]],
	[6, Generator.Tier.MEDIUM, ["armor_chain", "weapon_ice_sword", "healing_potion"]],
	[6, Generator.Tier.HARD, ["armor_chain", "weapon_ice_sword", "healing_potion"]],
	[7, Generator.Tier.HARD, ["armor_scale", "weapon_fire_sword", "healing_potion"]],
	[8, Generator.Tier.MEDIUM, ["armor_scale", "weapon_fire_sword", "healing_potion"]],
	[1000, Generator.Tier.HARD, ["armor_plate", "healing_potion"]]
])):
	# arrange
	var dungeon_level = parameters[0]
	var tier = parameters[1]
	var expected_scenes = parameters[2]

	# act
	var actual_scenes = _scene_names(dungeon_generator.item_generator._get_item_pool(dungeon_level, tier))

	# assert
	assert_eq(actual_scenes, expected_scenes)


func _scene_names(scenes: Array[PackedScene]) -> Array[String]:
	var names: Array[String] = []
	for scene in scenes:
		names.append(scene.resource_path.get_file().get_basename())
	return names


func _make_enemy_scene(level: int, category: EnemyStats.Category) -> PackedScene:
	var enemy := Enemy.new()
	enemy.stats = EnemyStats.new()
	enemy.stats.level = level
	enemy.stats.category = category
	var scene := PackedScene.new()
	scene.pack(enemy)
	enemy.free()
	return scene


func test_place_enemies():
	# arrange
	var root_node = Branch.new(Vector2i.ZERO, Vector2i(20, 20))
	var paths: Array[Dictionary] = []
	seed(4711)
	root_node.split(3, paths)
	var floors = dungeon_generator._place_rooms(root_node)
	dungeon_generator._place_paths(paths, floors)
	var rooms := root_node.get_leaves()
	rooms[0].type = Room.Type.STAIRS
	rooms[rooms.size() - 1].type = Room.Type.STAIRS
	dungeon_generator._configure_room_entrances(rooms, floors)
	
	# act
	var enemies = dungeon_generator._place_enemies(root_node, 1)
	
	# assert
	assert_true(enemies.size() > 0, "Enemies should be placed in the dungeon")
	for enemy in enemies:
		var tile = Vector2i(enemy.position)
		assert_has(floors, tile)
		var room_found = false
		var enemy_room_index := -1
		for room_index in range(rooms.size()):
			var room = rooms[room_index]
			var room_rect: Rect2i = room.get_room_rect()
			if not room_rect.has_point(tile):
				continue
			room_found = true
			enemy_room_index = room_index
			var next_to_entrance = false
			for direction in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var neighbor: Vector2i = tile + direction
				if not room_rect.has_point(neighbor) and neighbor in floors:
					next_to_entrance = true
			assert_true(next_to_entrance, "Enemy should be next to a room entrance")
		assert_true(room_found, "Enemy should be inside a room")
		if room_found:
			var tier := dungeon_generator.enemy_generator._get_room_tier(float(enemy_room_index) / rooms.size())
			var allowed_scenes := _scene_names(dungeon_generator.enemy_generator._get_enemy_pool(1, tier))
			assert_has(allowed_scenes, enemy.scene_file_path.get_file().get_basename())

	# tear down
	for enemy in enemies:
		enemy.free()


func test_place_items():
	# arrange
	seed(4711)
	var root_node = Branch.new(Vector2i.ZERO, Vector2i(20, 20))
	var paths: Array[Dictionary] = []
	root_node.split(3, paths)
	var rooms := root_node.get_leaves()
	rooms[0].type = Room.Type.STAIRS
	rooms[rooms.size() - 1].type = Room.Type.STAIRS
	
	# act
	var items = dungeon_generator._place_items(root_node, 1)
	
	# assert
	assert_true(items.size() > 0, "Items should be placed in the dungeon")
	for item in items:
		assert_true(item is ItemScene, "Generated item should be an ItemScene")
		var item_tile := Vector2i(item.position)
		var room_found := false
		for room_index in range(rooms.size()):
			if not rooms[room_index].get_room_rect().has_point(item_tile):
				continue
			room_found = true
			var tier := dungeon_generator.item_generator._get_room_tier(float(room_index) / rooms.size())
			var allowed_scenes := _scene_names(dungeon_generator.item_generator._get_item_pool(1, tier))
			assert_has(allowed_scenes, item.scene_file_path.get_file().get_basename())
			var eligible_levels := dungeon_generator.item_generator._get_eligible_content_levels(1, tier)
			var is_level_eligible := item.get_level() == GoodResource.LEVEL_ALL_DUNGEON_LEVELS or eligible_levels.has(item.get_level())
			assert_true(is_level_eligible, "Generated item level should be eligible for its room tier")
			break
		assert_true(room_found, "Item should be inside a room")
	
	# tear down
	for item in items:
		item.free()
