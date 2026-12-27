extends GutTest

func test_enemy_level_defaults_to_one():
	# arrange
	var stats := EnemyStats.new()

	# act
	var actual_level = stats.level

	# assert
	assert_eq(actual_level, 1)
	assert_eq(stats.category, EnemyStats.Category.NORMAL)


func test_good_level_defaults_to_one():
	# arrange
	var good := GoodResource.new()

	# act
	var actual_level = good.level

	# assert
	assert_eq(actual_level, 1)


func test_procedural_enemy_levels(parameters = use_parameters([
	["slimes/slime_yellow_stats", 1],
	["slimes/slime_cyan_stats", 2],
	["slimes/slime_magenta_stats", 3],
	["slimes/slime_green_stats", 4],
	["slimes/slime_stats", 5],
	["slimes/slime_red_stats", 6],
])):
	# arrange
	var stats: EnemyStats = load("res://procedural/enemies/%s.tres" % parameters[0])

	# act
	var actual_level = stats.level

	# assert
	assert_eq(actual_level, parameters[1])


func test_healing_potion_uses_all_levels_sentinel():
	# arrange
	var good: GoodResource = load("res://procedural/items/healing_potion_good.tres")

	# act
	var actual_level = good.level

	# assert
	assert_eq(actual_level, GoodResource.LEVEL_ALL_DUNGEON_LEVELS)


func after_each():
	GameSession.difficulty_level = GameSession.DifficultyLevel.NORMAL


func test_unset_hard_values_fall_back_to_normal():
	# arrange
	var stats := EnemyStats.new()
	stats.max_hit_points = 4
	stats.damage = 2
	stats.armor = 1
	stats.max_number = 50
	stats.time_limit = 25
	var normal_score := stats.get_score()
	
	# act
	GameSession.difficulty_level = GameSession.DifficultyLevel.HARD
	
	# assert
	assert_eq(stats.get_max_hit_points(), 4)
	assert_eq(stats.get_damage(), 2)
	assert_eq(stats.get_armor(), 1)
	assert_eq(stats.get_max_number(), 50)
	assert_eq(stats.get_time_limit(), 25)
	assert_eq(stats.get_arithmetic(), stats.arithmetic)
	assert_eq(stats.get_score(), normal_score)


func test_hard_time_limit_not_set_falls_back_to_normal_time_limit():
	# arrange
	var stats := EnemyStats.new()
	stats.time_limit = 20
	stats.hard_time_limit = EnemyStats.NOT_SET
	
	# act
	GameSession.difficulty_level = GameSession.DifficultyLevel.HARD
	
	# assert
	assert_eq(stats.get_time_limit(), 20)
	assert_true(stats.has_time_limit())


func test_get_hurt_sound_falls_back_to_default_when_empty():
	# arrange
	var stats := EnemyStats.new()
	
	# act
	var actual_sound = stats.get_hurt_sound()
	
	# assert
	assert_eq(actual_sound, Sound.hurt_enemy)


func test_get_hurt_sound_returns_single_configured_sound():
	# arrange
	var stats := EnemyStats.new()
	var sound := AudioStreamWAV.new()
	stats.hurt_sounds = [sound]
	
	# act
	var actual_sound = stats.get_hurt_sound()
	
	# assert
	assert_eq(actual_sound, sound)


func test_get_hurt_sound_returns_one_of_the_configured_sounds():
	# arrange
	var stats := EnemyStats.new()
	stats.hurt_sounds = [AudioStreamWAV.new(), AudioStreamWAV.new(), AudioStreamWAV.new()]
	
	# act
	var actual_sound = stats.get_hurt_sound()
	
	# assert
	assert_has(stats.hurt_sounds, actual_sound)


func test_get_death_sound_falls_back_to_default_when_empty():
	# arrange
	var stats := EnemyStats.new()
	
	# act
	var actual_sound = stats.get_death_sound()
	
	# assert
	assert_eq(actual_sound, Sound.death_enemy)


func test_get_death_sound_returns_one_of_the_configured_sounds():
	# arrange
	var stats := EnemyStats.new()
	stats.death_sounds = [AudioStreamWAV.new(), AudioStreamWAV.new(), AudioStreamWAV.new()]
	
	# act
	var actual_sound = stats.get_death_sound()
	
	# assert
	assert_has(stats.death_sounds, actual_sound)
