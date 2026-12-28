class_name DungeonFloor

const NO_STAIRS: Vector2i = Vector2i(-1, -1)

var id: String = ""
var root_node: Branch
var start_position: Vector2i
var end_position: Vector2i
var stairs_up_position: Vector2i
var stairs_down_position: Vector2i = NO_STAIRS
var floor_arr: Array[Vector2i] = []
var wall_arr: Array[Vector2i] = []
var enemies: Array[Enemy] = []
var boss_enemy_indices: Array[int] = []
var items: Array[ItemScene] = []


func _init(a_root_node: Branch, a_start_position: Vector2i, a_end_position: Vector2i, a_floor_arr: Array[Vector2i], a_wall_arr: Array[Vector2i], a_enemies: Array[Enemy], a_items: Array[ItemScene]):
	root_node = a_root_node
	start_position = a_start_position
	end_position = a_end_position
	floor_arr = a_floor_arr
	wall_arr = a_wall_arr
	enemies = a_enemies
	items = a_items
	for index in enemies.size():
		if enemies[index].stats.category == EnemyStats.Category.BOSS:
			boss_enemy_indices.append(index)


func has_stairs_down() -> bool:
	return stairs_down_position != NO_STAIRS
