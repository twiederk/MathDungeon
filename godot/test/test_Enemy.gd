extends GutTest


const ENEMY_SCENE = preload("res://procedural/enemies/slimes/slime.tscn")

var enemy: Enemy


func before_each():
	enemy = add_child_autofree(ENEMY_SCENE.instantiate())
	watch_signals(enemy)


func after_each():
	enemy = null


func test_get_level_returns_attached_stats_level():
	# arrange
	var expected_level: int = enemy.stats.level

	# act
	var actual_level = enemy.get_level()

	# assert
	assert_eq(actual_level, expected_level)


func test_get_level_reflects_reassigned_stats():
	# arrange
	var updated_stats: EnemyStats = enemy.stats.duplicate()
	updated_stats.level = 7
	enemy.stats = updated_stats

	# act
	var actual_level = enemy.get_level()

	# assert
	assert_eq(actual_level, 7)


func test_nonlethal_damage_does_not_emit_defeated():
	# arrange
	enemy.hit_points = enemy.stats.get_max_hit_points()

	# act
	enemy.hurt(1)

	# assert
	assert_signal_not_emitted(enemy, "defeated")


func test_lethal_damage_emits_defeated():
	# arrange
	enemy.hit_points = enemy.stats.get_max_hit_points()

	# act
	enemy.hurt(100)

	# assert
	assert_signal_emitted(enemy, "defeated")


func test_lethal_damage_plays_death_sound():
	# arrange
	enemy.stats = enemy.stats.duplicate()
	var death_sound := AudioStreamWAV.new()
	enemy.stats.death_sounds = [death_sound]
	enemy.hit_points = enemy.stats.get_max_hit_points()

	# act
	enemy.hurt(100)

	# assert
	assert_has(_played_sound_streams(), death_sound)


func test_nonlethal_damage_plays_hurt_sound():
	# arrange
	var hurt_sound := AudioStreamWAV.new()
	enemy.stats = enemy.stats.duplicate()
	enemy.stats.hurt_sounds = [hurt_sound]
	enemy.hit_points = enemy.stats.get_max_hit_points()

	# act
	enemy.hurt(1)

	# assert
	assert_has(_played_sound_streams(), hurt_sound)


func _played_sound_streams() -> Array:
	var streams: Array = []
	for player: AudioStreamPlayer in Sound.sound_players:
		streams.append(player.stream)
	return streams
