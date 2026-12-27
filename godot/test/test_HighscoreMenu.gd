extends GutTest

const HIGHSCORE_MENU_SCENE = preload("res://gui/highscore_menu.tscn")

var highscore_menu: HighscoreMenu
var original_highscores: Array[Highscore] = []


func before_each():
	original_highscores = HighscoreManager.get_highscores()
	HighscoreManager.highscores = []
	highscore_menu = add_child_autofree(HIGHSCORE_MENU_SCENE.instantiate())


func after_each():
	highscore_menu = null
	HighscoreManager.highscores = original_highscores


func test_highscore_menu_displays_the_single_highscore_list():
	# assert
	assert_null(highscore_menu.get_node_or_null("CenterContainer/VBoxContainer/ModeButton"))
	var empty_label: Label = highscore_menu.highscore_container.get_child(0) as Label
	assert_eq(empty_label.text, "Noch keine Einträge")
