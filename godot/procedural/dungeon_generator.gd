class_name DungeonGenerator

const FIRST_PROCEDURAL_LEVEL := 1
const FIRST_PROCEDURAL_LEVEL_SIZE := Vector2i(39, 22)
const PROCEDURAL_LEVEL_SIZE_INCREMENT := Vector2i(5, 5)
const PROCEDURAL_LEVEL_GROWTH_INTERVAL := 2
const MAX_PROCEDURAL_LEVEL_SIZE := Vector2i(120, 120)
const FIRST_PROCEDURAL_LEVEL_SPLITS := 3
const PROCEDURAL_LEVEL_SPLIT_THRESHOLDS := [
	{"size": Vector2i(49, 32), "splits": 4},
	{"size": Vector2i(100, 80), "splits": 5}
]
const NO_SEED := 0

var enemy_generator := EnemyGenerator.new()


func generate_dungeon(
	catalog: Array[PackedScene] = EnemyGenerator.ENEMY_CATALOG,
	dungeon_id: String = ""
) -> Dungeon:
	var highest_boss_level := enemy_generator.get_highest_boss_level(catalog)
	if highest_boss_level == 0:
		return null
	var floor_configs: Array[FloorConfig] = []
	var boss_stats: Dictionary[int, EnemyStats] = {}
	for level_index in range(FIRST_PROCEDURAL_LEVEL, highest_boss_level + 1):
		floor_configs.append(create_floor_config(level_index))
		var boss_scene := enemy_generator._get_boss_scene_for_level(level_index, catalog)
		if boss_scene != null:
			var boss := boss_scene.instantiate() as Enemy
			boss_stats[level_index] = boss.stats.duplicate(true)
			boss.free()
	return Dungeon.new(floor_configs, boss_stats, catalog, dungeon_id)


func create_floor_config(level_index: int) -> FloorConfig:
	if level_index < FIRST_PROCEDURAL_LEVEL:
		push_error("Procedural level index must be at least one.")
		return null
	@warning_ignore("integer_division")
	var growth_steps := (level_index - FIRST_PROCEDURAL_LEVEL) / PROCEDURAL_LEVEL_GROWTH_INTERVAL
	var max_growth_steps_x := ceili(float(MAX_PROCEDURAL_LEVEL_SIZE.x - FIRST_PROCEDURAL_LEVEL_SIZE.x) / PROCEDURAL_LEVEL_SIZE_INCREMENT.x)
	var max_growth_steps_y := ceili(float(MAX_PROCEDURAL_LEVEL_SIZE.y - FIRST_PROCEDURAL_LEVEL_SIZE.y) / PROCEDURAL_LEVEL_SIZE_INCREMENT.y)
	var level_size := Vector2i(
		mini(MAX_PROCEDURAL_LEVEL_SIZE.x, FIRST_PROCEDURAL_LEVEL_SIZE.x + PROCEDURAL_LEVEL_SIZE_INCREMENT.x * mini(growth_steps, max_growth_steps_x)),
		mini(MAX_PROCEDURAL_LEVEL_SIZE.y, FIRST_PROCEDURAL_LEVEL_SIZE.y + PROCEDURAL_LEVEL_SIZE_INCREMENT.y * mini(growth_steps, max_growth_steps_y))
	)
	var level_seed := randi()
	while level_seed == NO_SEED:
		level_seed = randi()
	return FloorConfig.new(level_seed, level_size, get_splits_for_size(level_size), level_index)


func get_splits_for_size(level_size: Vector2i) -> int:
	var splits := FIRST_PROCEDURAL_LEVEL_SPLITS
	for threshold in PROCEDURAL_LEVEL_SPLIT_THRESHOLDS:
		if level_size.x >= threshold.size.x and level_size.y >= threshold.size.y:
			splits = threshold.splits
	return splits
