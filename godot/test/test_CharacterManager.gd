extends GutTest


func test_new_rpg_character_uses_procedural_name():
	# act
	var character: Character = CharacterManager._create_rpg_character()

	# assert
	assert_eq(character.display_name, "Spieler")
