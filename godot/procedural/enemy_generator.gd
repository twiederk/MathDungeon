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
const GOBLIN_BOSS_3_SCENE = preload("res://procedural/enemies/goblins/goblin_boss_3.tscn")
const GOBLIN_BOSS_5_SCENE = preload("res://procedural/enemies/goblins/goblin_boss_5.tscn")
const GOBLIN_BOSS_7_SCENE = preload("res://procedural/enemies/goblins/goblin_boss_7.tscn")
const GOBLIN_FIGHTER_SCENE = preload("res://procedural/enemies/goblins/goblin_mace_leather_shield.tscn")
const ENEMY_CATALOG: Array[PackedScene] = [
	GOBLIN_SCOUT_SCENE,
	GOBLIN_SOLDIER_SCENE,
	GOBLIN_GUARD_SCENE,
	GOBLIN_GLADIATOR_SCENE,
	GOBLIN_RAIDER_SCENE,
	GOBLIN_WARLORD_SCENE,
	GOBLIN_BOSS_3_SCENE,
	GOBLIN_BOSS_5_SCENE,
	GOBLIN_BOSS_7_SCENE,
	GOBLIN_FIGHTER_SCENE,
]
const SLIME_CATALOG: Array[PackedScene] = [
	preload("res://procedural/enemies/slimes/slime_yellow.tscn"),
	preload("res://procedural/enemies/slimes/slime_cyan.tscn"),
	preload("res://procedural/enemies/slimes/slime_magenta.tscn"),
	preload("res://procedural/enemies/slimes/slime_green.tscn"),
	preload("res://procedural/enemies/slimes/slime.tscn"),
	preload("res://procedural/enemies/slimes/slime_red.tscn"),
	preload("res://procedural/enemies/slimes/slime_boss_3.tscn"),
]


func generate_enemies(
	root_node: Branch,
	dungeon_level: int,
	highest_boss_level: int = -1,
	boss_catalog: Array[PackedScene] = ENEMY_CATALOG
) -> Array[Enemy]:
	var enemies: Array[Enemy] = []
	var rooms := root_node.get_leaves()
	var boss_scene := _get_boss_scene_for_level(dungeon_level, boss_catalog)
	var boss_room := _select_boss_room(rooms, dungeon_level, highest_boss_level, boss_catalog)
	if boss_scene != null and boss_room == null:
		return enemies
	if boss_room != null:
		boss_room.type = Room.Type.BOSS

	var easy_enemies := _get_enemy_pool(dungeon_level, Generator.Tier.EASY, boss_catalog)
	var medium_enemies := _get_enemy_pool(dungeon_level, Generator.Tier.MEDIUM, boss_catalog)
	var hard_enemies := _get_enemy_pool(dungeon_level, Generator.Tier.HARD, boss_catalog)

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

	if boss_scene != null:
		enemies.append(_create_boss(boss_scene, boss_room))

	return enemies


func _get_enemy_pool(dungeon_level: int, tier: int, catalog: Array[PackedScene] = ENEMY_CATALOG) -> Array[PackedScene]:
	var max_level := _get_max_enemy_level(catalog)
	var effective_level := clampi(dungeon_level, 1, max_level)
	var eligible_levels := _get_eligible_content_levels(effective_level, tier)
	var enemy_pool: Array[PackedScene] = []
	for enemy_scene in catalog:
		var enemy := enemy_scene.instantiate() as Enemy
		var enemy_level := enemy.get_level()
		var is_normal := enemy.stats.category == EnemyStats.Category.NORMAL
		enemy.free()
		if is_normal and eligible_levels.has(enemy_level):
			enemy_pool.append(enemy_scene)
	return enemy_pool


func _get_max_enemy_level(catalog: Array[PackedScene] = ENEMY_CATALOG) -> int:
	var max_level := 1
	for enemy_scene in catalog:
		var enemy := enemy_scene.instantiate() as Enemy
		var enemy_level := enemy.get_level()
		var is_normal := enemy.stats.category == EnemyStats.Category.NORMAL
		enemy.free()
		if is_normal:
			max_level = maxi(max_level, enemy_level)
	return max_level


func get_highest_boss_level(catalog: Array[PackedScene] = ENEMY_CATALOG) -> int:
	var max_level := 0
	for enemy_scene in catalog:
		var enemy := enemy_scene.instantiate() as Enemy
		var enemy_level := enemy.get_level()
		var is_boss := enemy.stats.category == EnemyStats.Category.BOSS
		enemy.free()
		if is_boss:
			max_level = maxi(max_level, enemy_level)
	if max_level == 0:
		push_error("Enemy catalog contains no BOSS enemies.")
	return max_level


func _get_boss_scene_for_level(dungeon_level: int, catalog: Array[PackedScene] = ENEMY_CATALOG) -> PackedScene:
	for enemy_scene in catalog:
		var enemy := enemy_scene.instantiate() as Enemy
		var matches_level := enemy.get_level() == dungeon_level
		var is_boss := enemy.stats.category == EnemyStats.Category.BOSS
		enemy.free()
		if matches_level and is_boss:
			return enemy_scene
	return null


func _select_boss_room(
	rooms: Array[Room],
	dungeon_level: int,
	highest_boss_level: int,
	boss_catalog: Array[PackedScene] = ENEMY_CATALOG
) -> Room:
	if _get_boss_scene_for_level(dungeon_level, boss_catalog) == null:
		return null
	if dungeon_level == highest_boss_level:
		if rooms.is_empty():
			push_error("No room available for the final boss on dungeon floor %d." % dungeon_level)
			return null
		return rooms[rooms.size() - 1]
	return _select_prepared_room(rooms, dungeon_level, boss_catalog)


func _select_prepared_room(rooms: Array[Room], dungeon_level: int, boss_catalog: Array[PackedScene] = ENEMY_CATALOG) -> Room:
	var boss_scene := _get_boss_scene_for_level(dungeon_level, boss_catalog)
	if boss_scene == null:
		return null
	var selected: Room = null
	var largest_area := 0
	for room_index in range(1, rooms.size() - 1):
		var tier := _get_room_tier(float(room_index) / rooms.size())
		if tier != Generator.Tier.HARD:
			continue
		var room := rooms[room_index]
		var area := room.get_floor_tiles().size()
		if area > largest_area:
			selected = room
			largest_area = area
	if selected == null:
		var boss := boss_scene.instantiate() as Enemy
		var boss_name := boss.stats.name
		boss.free()
		push_error("No usable HARD-tier room for %s on dungeon floor %d." % [boss_name, dungeon_level])
	return selected


func _create_boss(boss_scene: PackedScene, room: Room) -> Enemy:
	var boss := boss_scene.instantiate() as Enemy
	boss.position = room.get_center()
	return boss


func _find_spawn_position(room: Room) -> Variant:
	var entrances := room.get_entrances()
	if not entrances.is_empty():
		return entrances[0]
	return room.get_center()
