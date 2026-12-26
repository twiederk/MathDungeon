class_name Dungeon

const UNKNOWN_FLOOR_ENEMY_COUNT := -1
const FLOOR_CLEAR_QUEST_ID := "procedural_floor_clear"

var _floor_configs: Array[FloorConfig] = []
var _floor_quests: Array[Quest] = []
var _boss_stats: Dictionary[int, EnemyStats] = {}
var _boss_catalog: Array[PackedScene] = []
var _floor_enemy_counts: Dictionary[int, int] = {}
var _cleared_enemies: Dictionary[int, Array] = {}
var _picked_up_items: Dictionary[int, Array] = {}
var dungeon_id: String = ""


func _init(
	floor_configs: Array[FloorConfig],
	boss_stats: Dictionary[int, EnemyStats] = {},
	boss_catalog: Array[PackedScene] = EnemyGenerator.ENEMY_CATALOG,
	p_dungeon_id: String = ""
) -> void:
	dungeon_id = p_dungeon_id
	_boss_catalog = boss_catalog.duplicate()
	for floor_config in floor_configs:
		_floor_configs.append(floor_config.duplicate())
		var floor_index := floor_config.level
		_floor_quests.append(Quest.new(
			"%s_%d" % [FLOOR_CLEAR_QUEST_ID, floor_index],
			"Ebene %d säubern" % floor_index,
			"Besiege alle Gegner auf Ebene %d." % floor_index
		))
	for floor_index in boss_stats:
		_boss_stats[floor_index] = boss_stats[floor_index].duplicate(true)


func get_floor_count() -> int:
	return _floor_configs.size()


func get_floor_quests() -> Array[Quest]:
	return _floor_quests.duplicate()


func get_boss_stats(floor_index: int) -> EnemyStats:
	if not _boss_stats.has(floor_index):
		return null
	return _boss_stats[floor_index].duplicate(true)


func get_boss_catalog() -> Array[PackedScene]:
	return _boss_catalog.duplicate()


func record_floor_enemy_count(floor_index: int, enemy_count: int) -> void:
	if floor_index < 1 or floor_index > _floor_configs.size() or enemy_count < 0:
		push_error("Cannot record an invalid floor index or enemy count.")
		return
	if _floor_enemy_counts.has(floor_index) and _floor_enemy_counts[floor_index] != enemy_count:
		push_error("Generated enemy count changed for floor %d." % floor_index)
		return
	_floor_enemy_counts[floor_index] = enemy_count


func get_floor_enemy_count(floor_index: int) -> int:
	return _floor_enemy_counts.get(floor_index, UNKNOWN_FLOOR_ENEMY_COUNT)


func get_floor_config(floor_index: int) -> FloorConfig:
	if floor_index < 1 or floor_index > _floor_configs.size():
		push_error("Dungeon floor index is outside the dungeon plan.")
		return null
	return _floor_configs[floor_index - 1].duplicate()


func mark_enemy_cleared(level_index: int, generated_index: int) -> void:
	_mark(_cleared_enemies, level_index, generated_index)


func mark_item_picked_up(level_index: int, generated_index: int) -> void:
	_mark(_picked_up_items, level_index, generated_index)


func is_enemy_cleared(level_index: int, generated_index: int) -> bool:
	return _cleared_enemies.get(level_index, []).has(generated_index)


func is_item_picked_up(level_index: int, generated_index: int) -> bool:
	return _picked_up_items.get(level_index, []).has(generated_index)


func _mark(store: Dictionary[int, Array], level_index: int, generated_index: int) -> void:
	if not store.has(level_index):
		store[level_index] = []
	if not store[level_index].has(generated_index):
		store[level_index].append(generated_index)
