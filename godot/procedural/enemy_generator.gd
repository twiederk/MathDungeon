class_name EnemyGenerator
extends Generator

const SPAWN_CHANCE_ENEMY_EASY = 80
const SPAWN_CHANCE_ENEMY_MEDIUM = 70
const SPAWN_CHANCE_ENEMY_HARD = 70

const GOBLIN_SCOUT_SCENE = preload("res://procedural/enemies/goblins/goblin_knife.tscn")
const GOBLIN_SOLDIER_SCENE = preload("res://procedural/enemies/goblins/goblin_dagger.tscn")
const GOBLIN_GUARD_SCENE = preload("res://procedural/enemies/goblins/goblin_spear.tscn")
const GOBLIN_GLADIATOR_SCENE = preload("res://procedural/enemies/goblins/goblin_sword_plate_shield.tscn")
const GOBLIN_RAIDER_SCENE = preload("res://procedural/enemies/goblins/goblin_sword_chain_mail.tscn")
const GOBLIN_WARLORD_SCENE = preload("res://procedural/enemies/goblins/goblin_ice_sword_chain_mail.tscn")
const ENEMY_CATALOG: Array[PackedScene] = [
	GOBLIN_SCOUT_SCENE,
	GOBLIN_SOLDIER_SCENE,
	GOBLIN_GUARD_SCENE,
	GOBLIN_GLADIATOR_SCENE,
	GOBLIN_RAIDER_SCENE,
	GOBLIN_WARLORD_SCENE,
]


func generate_enemies(root_node: Branch, dungeon_level: int) -> Array[Enemy]:
	var enemies: Array[Enemy] = []
	var easy_enemies := _get_enemy_pool(dungeon_level, Generator.Tier.EASY)
	var medium_enemies := _get_enemy_pool(dungeon_level, Generator.Tier.MEDIUM)
	var hard_enemies := _get_enemy_pool(dungeon_level, Generator.Tier.HARD)

	var rooms = root_node.get_leaves()
	var number_of_rooms = rooms.size()

	for room_index in range(number_of_rooms):
		var room: Room = rooms[room_index]
		if room.type != Room.Type.NORMAL:
			continue
		var room_progress: float = float(room_index) / number_of_rooms
		var tier := _get_room_tier(room_progress)
		var enemy_pool: Array[PackedScene] = []
		var spawn_chance: int = 0
		match tier:
			Generator.Tier.EASY:
				enemy_pool = easy_enemies
				spawn_chance = SPAWN_CHANCE_ENEMY_EASY
			Generator.Tier.MEDIUM:
				enemy_pool = medium_enemies
				spawn_chance = SPAWN_CHANCE_ENEMY_MEDIUM
			Generator.Tier.HARD:
				enemy_pool = hard_enemies
				spawn_chance = SPAWN_CHANCE_ENEMY_HARD

		if enemy_pool.is_empty() or randi_range(0, 100) > spawn_chance:
			continue
		var enemy_scene = enemy_pool.pick_random()
		var spawn_position = _find_spawn_position(room)
		if spawn_position == null:
			continue
		var enemy = enemy_scene.instantiate() as Enemy
		enemy.position = spawn_position
		enemies.append(enemy)

	return enemies


func _get_enemy_pool(dungeon_level: int, tier: int) -> Array[PackedScene]:
	var max_level := _get_max_enemy_level()
	var effective_level := clampi(dungeon_level, 1, max_level)
	var eligible_levels := _get_eligible_content_levels(effective_level, tier)
	var enemy_pool: Array[PackedScene] = []
	for enemy_scene in ENEMY_CATALOG:
		var enemy := enemy_scene.instantiate() as Enemy
		var enemy_level := enemy.get_level()
		enemy.free()
		if eligible_levels.has(enemy_level):
			enemy_pool.append(enemy_scene)
	return enemy_pool


func _get_max_enemy_level() -> int:
	var max_level := 1
	for enemy_scene in ENEMY_CATALOG:
		var enemy := enemy_scene.instantiate() as Enemy
		var enemy_level := enemy.get_level()
		enemy.free()
		max_level = maxi(max_level, enemy_level)
	return max_level


func _find_spawn_position(room: Room) -> Variant:
	var entrances := room.get_entrances()
	if not entrances.is_empty():
		return entrances[0]
	return room.get_center()
