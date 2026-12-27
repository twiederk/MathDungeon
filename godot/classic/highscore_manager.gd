extends Node

const HIGHSCORE_PATH := "user://high_scores"
const POINTS_PER_CORRECT_ANSWER: int = 10
const MAX_HIGHSCORES: int = 10
const NO_RANK: int = 0

var highscores: Array[Highscore] = []
var highscore_path := HIGHSCORE_PATH

signal highscores_updated


func _ready():
	_load_highscores()


func add_score(player_name: String, score: int, difficulty_level: GameSession.DifficultyLevel = GameSession.DifficultyLevel.NORMAL, correct_answers: int = 0) -> bool:
	var date_dict = Time.get_date_dict_from_system()
	var date_string = "%02d.%02d.%d" % [date_dict.day, date_dict.month, date_dict.year]
	var difficulty_string = "hard" if difficulty_level == GameSession.DifficultyLevel.HARD else "normal"
	var new_entry = Highscore.new(player_name, score, date_string, difficulty_string, correct_answers)
	
	highscores.append(new_entry)
	
	highscores.sort_custom(func(a, b): return a.score > b.score)
	
	if highscores.size() > MAX_HIGHSCORES:
		highscores = highscores.slice(0, MAX_HIGHSCORES)
	
	var made_highscore = false
	for entry in highscores:
		if entry.name == player_name and entry.score == score:
			made_highscore = true
			break
	
	_save_highscores()
	highscores_updated.emit()
	
	return made_highscore


func get_highscores() -> Array[Highscore]:
	return highscores.duplicate()


func is_highscore(score: int) -> bool:
	if highscores.size() < MAX_HIGHSCORES:
		return true
	return score > highscores[MAX_HIGHSCORES - 1].score


func get_rank(score: int) -> int:
	var rank: int = 1
	for entry in highscores:
		if score > entry.score:
			break
		rank += 1
	if rank > MAX_HIGHSCORES:
		return NO_RANK
	return rank


func _save_highscores() -> void:
	var save_file = FileAccess.open(highscore_path, FileAccess.WRITE)
	if save_file == null:
		print("Error: Could not open highscore file for writing")
		return
	
	var data_string = JSON.stringify(highscores.map(func(entry): return entry.to_dict()))
	save_file.store_string(data_string)
	save_file.close()


func _load_highscores() -> void:
	var path := highscore_path
	if not FileAccess.file_exists(path):
		highscores = []
		return
	
	var load_file = FileAccess.open(path, FileAccess.READ)
	if load_file == null:
		print("Error: Could not open highscore file for reading")
		highscores = []
		return
	
	var file_content = load_file.get_as_text()
	load_file.close()
	
	var parsed_data = JSON.parse_string(file_content)
	var loaded_highscores: Array[Highscore] = []
	if parsed_data != null and typeof(parsed_data) == TYPE_ARRAY:
		for data in parsed_data:
			loaded_highscores.append(Highscore.from_dict(data))
	highscores = loaded_highscores
