extends GutTest

const END_PORTAL_SCENE := preload("res://locations/end_portal.tscn")

var previous_character: Character


func before_each():
	previous_character = CharacterManager.current
	CharacterManager.current = Character.new()


func after_each():
	CharacterManager.current = previous_character


func test_twelfth_eye_updates_display_and_activates_portal():
	# arrange
	var eye := GoodResource.new()
	eye.id = "eye_of_ender"
	for i in 11:
		CharacterManager.current.equip_good(eye)
	var portal: EndPortal = add_child_autofree(END_PORTAL_SCENE.instantiate())
	assert_false(portal.active)
	assert_false(portal.inner_sprite_2d.visible)
	assert_true(portal.eyes_root.get_child(10).visible)
	assert_false(portal.eyes_root.get_child(11).visible)

	# act
	CharacterManager.current.equip_good(eye)

	# assert
	assert_true(portal.active)
	assert_true(portal.inner_sprite_2d.visible)
	assert_true(portal.eyes_root.get_child(11).visible)


func test_portal_initializes_active_when_character_already_has_twelve_eyes():
	# arrange
	var eye := GoodResource.new()
	eye.id = "eye_of_ender"
	for i in 12:
		CharacterManager.current.equip_good(eye)
	var portal: EndPortal = END_PORTAL_SCENE.instantiate()

	# act
	add_child_autofree(portal)

	# assert
	assert_true(portal.active)
	assert_true(portal.inner_sprite_2d.visible)
	assert_true(portal.eyes_root.get_child(11).visible)
