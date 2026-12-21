extends GutTest


func test_goblin_scenes_instantiate_with_their_sprite_strips(parameters = use_parameters([
	["goblin_knife", 10],
	["goblin_dagger", 4],
	["goblin_spear", 9],
	["goblin_sword_plate_shield", 7],
	["goblin_sword_chain_mail", 7],
	["goblin_ice_sword_chain_mail", 7],
	["goblin_boss_3", 8],
	["goblin_boss_5", 1],
	["goblin_boss_7", 1],
	["goblin_morning_star_plate", 1]
])):
	# arrange
	var base_path: String = "res://procedural/enemies/goblins/" + parameters[0]
	var packed_scene := load(base_path + ".tscn") as PackedScene

	# act
	var enemy := packed_scene.instantiate() as Enemy

	# assert
	assert_not_null(enemy.stats)
	var sprite := enemy.get_node("Sprite2D") as AnimatedSprite2D
	assert_eq(sprite.sprite_frames.get_frame_count("idle"), parameters[1])
	for index in range(parameters[1]):
		var frame := sprite.sprite_frames.get_frame_texture("idle", index) as AtlasTexture
		assert_eq(frame.atlas.resource_path, base_path + ".png")
		assert_eq(frame.region, Rect2(index * 32, 0, 32, 32))
	assert_not_null(enemy.get_node_or_null("DetectionArea/CollisionShape2D"))
	enemy.free()


func test_goblin_stats_and_equipment_drop_definitions(parameters = use_parameters([
	["goblin_knife", "Goblin-Späher", 1, EnemyStats.Category.NORMAL, [["weapon_knife", 0.5]]],
	["goblin_dagger", "Goblin-Soldat", 2, EnemyStats.Category.NORMAL, [["weapon_dagger", 0.5]]],
	["goblin_spear", "Goblin-Wache", 3, EnemyStats.Category.NORMAL, [["armor_padded", 0.2]]],
	["goblin_sword_plate_shield", "Goblin Gladiator", 4, EnemyStats.Category.NORMAL, [["weapon_sword", 0.5]]],
	["goblin_sword_chain_mail", "Goblin-Räuber", 5, EnemyStats.Category.NORMAL, [["weapon_sword", 0.3], ["armor_chain", 0.2]]],
	["goblin_ice_sword_chain_mail", "Goblin-Kriegsherr", 6, EnemyStats.Category.NORMAL, [["weapon_ice_sword", 0.2], ["armor_chain", 0.1]]],
	["goblin_king_red", "Goblin-König", 3, EnemyStats.Category.BOSS, [["weapon_sword", 1.0]]],
	["goblin_boss_5", "Goblin-Hauptmann", 5, EnemyStats.Category.BOSS, []],
	["goblin_boss_7", "Goblin-Fürst", 7, EnemyStats.Category.BOSS, []],
	["goblin_morning_star_plate", "Goblin-Ritter", 7, EnemyStats.Category.NORMAL, []]
])):
	# arrange
	var path: String = "res://procedural/enemies/goblins/" + parameters[0] + "_stats.tres"

	# act
	var stats := load(path) as EnemyStats

	# assert
	assert_eq(stats.name, parameters[1])
	assert_eq(stats.level, parameters[2])
	assert_eq(stats.category, parameters[3])
	assert_eq(stats.loot_drops.size(), parameters[4].size())
	for index in range(parameters[4].size()):
		var expected: Array = parameters[4][index]
		assert_eq(stats.loot_drops[index].item_scene.resource_path, "res://procedural/items/" + expected[0] + ".tscn")
		assert_almost_eq(stats.loot_drops[index].probability, expected[1], 0.001)


func test_replacement_combat_stats_preserve_existing_goblin_and_chief(parameters = use_parameters([
	["goblin_dagger", 4, 1, 0, 20],
	["goblin_sword_plate_shield", 6, 2, 1, 15],
	["goblin_king_red", 10, 3, 1, 15]
])):
	# arrange
	var path: String = "res://procedural/enemies/goblins/" + parameters[0] + "_stats.tres"

	# act
	var stats := load(path) as EnemyStats

	# assert
	assert_eq(stats.max_hit_points, parameters[1])
	assert_eq(stats.damage, parameters[2])
	assert_eq(stats.armor, parameters[3])
	assert_eq(stats.time_limit, parameters[4])
	assert_eq(stats.arithmetic, [0, 1, 2, 3])
	assert_eq(stats.hard_max_hit_points, 3)
	assert_eq(stats.hard_max_number, 40)
	assert_eq(stats.hard_time_limit, 30)


func test_king_drops_exactly_one_sword():
	# arrange
	var king := add_child_autofree(EnemyGenerator.GOBLIN_BOSS_3_SCENE.instantiate()) as Enemy
	var items_root: Node2D = add_child_autofree(Node2D.new())
	var dropper := LootDropper.new()

	# act
	var drops := dropper.drop_items(king, items_root)

	# assert
	assert_eq(drops.size(), 1)
	assert_eq(drops[0].scene_file_path, "res://procedural/items/weapon_sword.tscn")


func test_raider_drops_both_items_when_both_rolls_succeed():
	# arrange
	var scene := load("res://procedural/enemies/goblins/goblin_sword_chain_mail.tscn") as PackedScene
	var raider := add_child_autofree(scene.instantiate()) as Enemy
	raider.stats = raider.stats.duplicate(true)
	for drop in raider.stats.loot_drops:
		drop.probability = 1.0
	var items_root: Node2D = add_child_autofree(Node2D.new())
	var dropper := LootDropper.new()

	# act
	var drops := dropper.drop_items(raider, items_root)

	# assert
	assert_eq(drops.size(), 2)
	assert_eq(drops[0].scene_file_path, "res://procedural/items/weapon_sword.tscn")
	assert_eq(drops[1].scene_file_path, "res://procedural/items/armor_chain.tscn")
