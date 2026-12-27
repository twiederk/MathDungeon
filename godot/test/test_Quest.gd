extends GutTest


func test_title_without_an_achievement_returns_the_quest_title():
	# arrange
	var quest := Quest.new("procedural_floor_clear", "Ebene säubern", "Besiege alle Gegner dieser Ebene.")

	# act
	var title := quest.get_title()

	# assert
	assert_eq("Ebene säubern", title)


func test_title_includes_the_formatted_achievement_bonus():
	# arrange
	var quest := Quest.new("dungeon", "Dungeon säubern", "Besiege alle Gegner.", "dungeon")

	# act
	var title := quest.get_title()

	# assert
	assert_eq("Dungeon säubern (+500 Punkte)", title)
