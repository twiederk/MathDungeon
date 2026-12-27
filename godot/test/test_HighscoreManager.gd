extends GutTest

const TEST_HIGHSCORE_PATH := "user://test_high_scores"

var original_highscores: Array[Highscore] = []
var original_highscore_path: String


func before_each():
	original_highscores = HighscoreManager.get_highscores()
	original_highscore_path = HighscoreManager.highscore_path
	HighscoreManager.highscores = []
	HighscoreManager.highscore_path = TEST_HIGHSCORE_PATH


func after_each():
	HighscoreManager.highscores = original_highscores
	HighscoreManager.highscore_path = original_highscore_path
	if FileAccess.file_exists(TEST_HIGHSCORE_PATH):
		DirAccess.remove_absolute(TEST_HIGHSCORE_PATH)
	GameSession.reset()


func test_score_is_restored_from_its_file():
	# arrange
	HighscoreManager.add_score("Player", 123)
	HighscoreManager.highscores = []

	# act
	HighscoreManager._load_highscores()

	# assert
	var entries := HighscoreManager.get_highscores()
	assert_eq(entries.size(), 1)
	if entries.size() != 1:
		return
	assert_eq(entries[0].name, "Player")
	assert_eq(entries[0].score, 123)


func test_highscore_list_is_capped_at_maximum_and_sorted():
	# act
	for i in range(HighscoreManager.MAX_HIGHSCORES + 5):
		HighscoreManager.add_score("Player%d" % i, i)
	var entries := HighscoreManager.get_highscores()

	# assert
	assert_eq(entries.size(), HighscoreManager.MAX_HIGHSCORES)
	assert_eq(entries[0].score, HighscoreManager.MAX_HIGHSCORES + 4)
	assert_eq(entries[-1].score, 5)


func test_is_highscore_returns_true_when_list_is_not_full():
	# act
	var is_highscore := HighscoreManager.is_highscore(1)

	# assert
	assert_true(is_highscore)


func test_is_highscore_requires_a_score_above_the_last_entry_when_full():
	# arrange
	_fill_highscores(HighscoreManager.MAX_HIGHSCORES)

	# assert
	assert_false(HighscoreManager.is_highscore(1))
	assert_true(HighscoreManager.is_highscore(101))


func test_get_rank_returns_first_rank_for_an_empty_list():
	# act
	var rank := HighscoreManager.get_rank(1)

	# assert
	assert_eq(rank, 1)


func test_get_rank_returns_first_rank_when_the_score_beats_all_entries():
	# arrange
	_fill_highscores(HighscoreManager.MAX_HIGHSCORES)

	# act
	var rank := HighscoreManager.get_rank(1000)

	# assert
	assert_eq(rank, 1)


func test_get_rank_places_an_equal_score_below_the_existing_entry():
	# arrange
	_fill_highscores(HighscoreManager.MAX_HIGHSCORES)

	# act
	var rank := HighscoreManager.get_rank(80)

	# assert
	assert_eq(rank, 4)


func test_get_rank_returns_no_rank_when_the_full_list_is_better():
	# arrange
	_fill_highscores(HighscoreManager.MAX_HIGHSCORES)

	# act
	var rank := HighscoreManager.get_rank(1)

	# assert
	assert_eq(rank, HighscoreManager.NO_RANK)


func test_get_rank_returns_the_next_free_rank_in_a_partially_filled_list():
	# arrange
	_fill_highscores(3)

	# act
	var rank := HighscoreManager.get_rank(1)

	# assert
	assert_eq(rank, 4)


func _fill_highscores(count: int, top_score: int = 100) -> void:
	var entries: Array[Highscore] = []
	for i in range(count):
		entries.append(Highscore.new("Player%d" % i, top_score - i * 10))
	HighscoreManager.highscores = entries
