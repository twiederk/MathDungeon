class_name ProceduralGameSession


const FIRST_PROCEDURAL_LEVEL := DungeonGenerator.FIRST_PROCEDURAL_LEVEL
const FIRST_PROCEDURAL_LEVEL_SIZE := DungeonGenerator.FIRST_PROCEDURAL_LEVEL_SIZE
const FIRST_PROCEDURAL_LEVEL_SPLITS := DungeonGenerator.FIRST_PROCEDURAL_LEVEL_SPLITS
const PROCEDURAL_CLEAR_BONUSES := {3: 500, 4: 1000, 5: 2000}
const NO_SEED := 0


var procedural_level: int = FIRST_PROCEDURAL_LEVEL
var dungeon_generator := DungeonGenerator.new()
var dungeon: Dungeon
var procedural_spawn_at_end: bool = false


func start_procedural_run() -> FloorConfig:
	reset_procedural_progression()
	dungeon = dungeon_generator.generate_dungeon()
	if dungeon == null:
		return null
	return get_procedural_floor_config(FIRST_PROCEDURAL_LEVEL)


func reset_procedural_progression() -> void:
	procedural_level = FIRST_PROCEDURAL_LEVEL
	dungeon = null
	procedural_spawn_at_end = false


func mark_enemy_cleared(level_index: int, generated_index: int) -> void:
	dungeon.mark_enemy_cleared(level_index, generated_index)


func mark_item_picked_up(level_index: int, generated_index: int) -> void:
	dungeon.mark_item_picked_up(level_index, generated_index)


func is_enemy_cleared(level_index: int, generated_index: int) -> bool:
	return dungeon.is_enemy_cleared(level_index, generated_index)


func is_item_picked_up(level_index: int, generated_index: int) -> bool:
	return dungeon.is_item_picked_up(level_index, generated_index)


func get_procedural_floor_config(level_index: int) -> FloorConfig:
	if dungeon == null:
		push_error("A procedural dungeon must be active to request a floor config.")
		return null
	return dungeon.get_floor_config(level_index)


func get_procedural_clear_bonus(splits: int) -> int:
	return PROCEDURAL_CLEAR_BONUSES[clampi(splits, 3, 5)]


func _get_splits_for_size(level_size: Vector2i) -> int:
	return dungeon_generator.get_splits_for_size(level_size)
