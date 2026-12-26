class_name ProceduralGameSession


const FIRST_PROCEDURAL_LEVEL := DungeonGenerator.FIRST_PROCEDURAL_LEVEL
const FIRST_PROCEDURAL_LEVEL_SIZE := DungeonGenerator.FIRST_PROCEDURAL_LEVEL_SIZE
const FIRST_PROCEDURAL_LEVEL_SPLITS := DungeonGenerator.FIRST_PROCEDURAL_LEVEL_SPLITS
const GOBLIN_DUNGEON_ID := "goblin"
const SLIME_DUNGEON_ID := "slime"
const PROCEDURAL_CLEAR_BONUSES := {3: 500, 4: 1000, 5: 2000}
const NO_SEED := 0


var procedural_level: int = FIRST_PROCEDURAL_LEVEL
var dungeon_generator := DungeonGenerator.new()
var dungeons: Array[Dungeon] = []
var dungeon: Dungeon
var procedural_spawn_at_end: bool = false


func start_procedural_run() -> bool:
	reset_procedural_progression()
	var goblin_dungeon := dungeon_generator.generate_dungeon(
		EnemyGenerator.ENEMY_CATALOG,
		GOBLIN_DUNGEON_ID
	)
	var slime_dungeon := dungeon_generator.generate_dungeon(
		EnemyGenerator.SLIME_CATALOG,
		SLIME_DUNGEON_ID
	)
	if goblin_dungeon == null or slime_dungeon == null:
		return false
	dungeons.assign([goblin_dungeon, slime_dungeon])
	return true


func select_dungeon(dungeon_id: String) -> bool:
	for planned_dungeon in dungeons:
		if planned_dungeon.dungeon_id != dungeon_id:
			continue
		dungeon = planned_dungeon
		procedural_level = FIRST_PROCEDURAL_LEVEL
		procedural_spawn_at_end = false
		return true
	push_error("Unknown procedural dungeon identity: %s." % dungeon_id)
	return false


func reset_procedural_progression() -> void:
	procedural_level = FIRST_PROCEDURAL_LEVEL
	dungeon = null
	dungeons.clear()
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
		push_error("No procedural dungeon is active.")
		return null
	return dungeon.get_floor_config(level_index)


func get_procedural_clear_bonus(splits: int) -> int:
	return PROCEDURAL_CLEAR_BONUSES[clampi(splits, 3, 5)]


func _get_splits_for_size(level_size: Vector2i) -> int:
	return dungeon_generator.get_splits_for_size(level_size)
