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
	["goblin_mace_leather_shield", 1]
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


func test_loot_dropper_creates_each_item_when_all_rolls_succeed():
	# arrange
	var enemy: Enemy = autofree(Enemy.new())
	enemy.stats = EnemyStats.new()
	for index in range(2):
		var drop := LootDropDefinition.new()
		drop.item_scene = preload("res://procedural/items/weapon_sword.tscn")
		drop.probability = 1.0
		enemy.stats.loot_drops.append(drop)
	var items_root: Node2D = add_child_autofree(Node2D.new())
	var dropper := LootDropper.new()

	# act
	var drops := dropper.drop_items(enemy, items_root)

	# assert
	assert_eq(drops.size(), enemy.stats.loot_drops.size())
	for index in range(drops.size()):
		assert_eq(drops[index].scene_file_path, enemy.stats.loot_drops[index].item_scene.resource_path)
