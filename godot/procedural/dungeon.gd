class_name Dungeon

var _floor_configs: Array[FloorConfig] = []
var _cleared_enemies: Dictionary[int, Array] = {}
var _picked_up_items: Dictionary[int, Array] = {}


func _init(floor_configs: Array[FloorConfig]) -> void:
	for floor_config in floor_configs:
		_floor_configs.append(floor_config.duplicate())


func get_floor_count() -> int:
	return _floor_configs.size()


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
