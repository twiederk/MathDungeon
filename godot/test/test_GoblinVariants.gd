extends GutTest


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
