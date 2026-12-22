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
	var quest := Quest.new("dungeon", "Erobere 4 Dungeons", "Besiege alle Bewohner von 4 Dungeons.", "dungeon_4")

	# act
	var title := quest.get_title()

	# assert
	assert_eq("Erobere 4 Dungeons (+2.000 Punkte)", title)
