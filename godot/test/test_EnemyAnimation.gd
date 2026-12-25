extends GutTest


const ANIMATED_ENEMY_SCENE = preload("res://procedural/enemies/slimes/slime.tscn")
const STATIC_ENEMY_SCENE = preload("res://enemies/zombie.tscn")


func test_slime_variants_load_their_moved_resources(color = use_parameters([
	"cyan", "green", "magenta", "red", "yellow"
])):
	# arrange
	var scene: PackedScene = load("res://procedural/enemies/slimes/slime_%s.tscn" % color)

	# act
	var slime := autofree(scene.instantiate()) as Enemy

	# assert
	var sprite := slime.get_node("Sprite2D") as AnimatedSprite2D
	assert_not_null(slime.stats)
	assert_not_null(sprite.sprite_frames.get_frame_texture(sprite.animation, 0))
	assert_not_null((sprite.material as ShaderMaterial).shader)


func test_animated_enemy_starts_on_seeded_frame_and_keeps_playing():
	# arrange
	var animated_enemy := ANIMATED_ENEMY_SCENE.instantiate() as Enemy
	var sprite := animated_enemy.get_node("Sprite2D") as AnimatedSprite2D
	var frame_count := sprite.sprite_frames.get_frame_count(sprite.animation)
	var candidate_seed := 1
	var expected_frame := 0
	while expected_frame == 0:
		seed(candidate_seed)
		expected_frame = randi_range(0, frame_count - 1)
		candidate_seed += 1
	seed(candidate_seed - 1)

	# act
	add_child_autofree(animated_enemy)

	# assert
	assert_eq(sprite.frame, expected_frame)
	assert_true(sprite.is_playing())


func test_static_enemy_keeps_configured_sprite_frame():
	# arrange
	var static_enemy := STATIC_ENEMY_SCENE.instantiate() as Enemy
	var sprite := static_enemy.get_node("Sprite2D") as Sprite2D
	var expected_frame := sprite.frame

	# act
	add_child_autofree(static_enemy)

	# assert
	assert_eq(sprite.frame, expected_frame)
