class_name Player
extends CharacterBody2D

@export var SPEED: float = 200.0
const SPRINT_MULTIPLIER: float = 1.4

@onready var camera_2d: Camera2D = $Camera2D
@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D")
@onready var animation_tree: AnimationTree = get_node_or_null("AnimationTree")


func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * _speed()
	move_and_slide()
	_update_visuals(dir, get_real_velocity())


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("use_potion"):
		CharacterManager.current.use_healing_potion()


func _update_visuals(direction: Vector2, _actual_velocity: Vector2) -> void:
	if sprite_2d == null or animation_tree == null:
		return
	var is_moving := direction != Vector2.ZERO
	animation_tree.set("parameters/conditions/is_moving", is_moving)
	animation_tree.set("parameters/conditions/is_idle", not is_moving)
	if is_moving:
		animation_tree.set("parameters/move/blend_position", direction)
	if direction.x < 0:
		sprite_2d.flip_h = true
	elif direction.x > 0:
		sprite_2d.flip_h = false


func _speed() -> float:
	if Input.is_action_pressed("sprint"):
		return SPEED * SPRINT_MULTIPLIER
	return SPEED


func set_camera_limits(north_limit: float, south_limit: float, west_limit: float, east_limit: float) -> void:
	camera_2d.set_limit(SIDE_LEFT, int(west_limit))
	camera_2d.set_limit(SIDE_RIGHT, int(east_limit))
	camera_2d.set_limit(SIDE_TOP, int(north_limit))
	camera_2d.set_limit(SIDE_BOTTOM, int(south_limit))
