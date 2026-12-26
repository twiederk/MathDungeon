extends GutTest

const STATS_SHEET_SCENE = preload("res://gui/stats_sheet.tscn")

var previous_character: Character
var procedural_stats_sheet: StatsSheet


func after_each():
	GameSession.spawn_point = GameSession.SpawnPoint.START
	if previous_character != null:
		CharacterManager.current = previous_character
	previous_character = null
	procedural_stats_sheet = null


func _build_level(scene_path: String, portal: NetherPortal) -> WorldLevel:
	var level = autofree(WorldLevel.new())
	level.scene_file_path = scene_path
	level.nether_portal = portal
	return level


func test_classic_world_scene_titles(parameters = use_parameters([
	["res://classic/overworld.tscn", "Oberwelt"],
	["res://classic/nether.tscn", "Nether"],
	["res://classic/end.tscn", "Das Ende"],
	["res://classic/ancient_city.tscn", "Antike Stadt"]
])):
	# arrange
	var scene = load(parameters[0]) as PackedScene
	var level = autofree(scene.instantiate())

	# act
	var title = level._get_world_title()

	# assert
	assert_eq(title, parameters[1])


func test_get_start_position_uses_the_nether_portal_marker():
	# arrange
	var portal = autofree(NetherPortal.new())
	var spawn_marker = autofree(Marker2D.new())
	spawn_marker.position = Vector2(12, 34)
	portal.spawn_point = spawn_marker
	var level = _build_level("res://procedural/proc_gen_world.tscn", portal)
	GameSession.spawn_point = GameSession.SpawnPoint.NETHER_PORTAL

	# act
	var start_position = level.get_start_position()

	# assert
	assert_eq(start_position, spawn_marker.global_position)


func test_player_stats_sheet_uses_the_current_character_name():
	# arrange
	previous_character = CharacterManager.current
	var character := Character.new()
	character.display_name = "Alex"
	CharacterManager.current = character
	var level = autofree(WorldLevel.new())
	var stats_sheet: StatsSheet = add_child_autofree(STATS_SHEET_SCENE.instantiate())
	level.player_stats_sheet = stats_sheet
	var name_label: Label = stats_sheet.get_node("VBoxContainer/NameLabel")

	# act
	level._setup_character_stats()

	# assert
	assert_true(name_label.visible)
	assert_eq(name_label.text, character.display_name)


func test_procedural_hud_updates_health_after_character_change():
	# arrange
	var character := _setup_procedural_stats()

	# act
	character.hit_points = 3

	# assert
	assert_eq(procedural_stats_sheet.health_meter_widget.full.size.x, 32.0)


func test_procedural_hud_updates_damage_after_weapon_change():
	# arrange
	var character := _setup_procedural_stats()
	var weapon := WeaponResource.new()
	weapon.damage = 3

	# act
	character.inventory.equip_weapon(weapon)

	# assert
	assert_eq(procedural_stats_sheet.damage_label.text, "Schaden: 3")


func test_procedural_hud_updates_armor_after_equipment_change():
	# arrange
	var character := _setup_procedural_stats()
	var armor := ArmorResource.new()
	armor.armor = 2

	# act
	character.inventory.equip_armor(armor)

	# assert
	assert_eq(procedural_stats_sheet.armor_label.text, "Rüstung: 2")


func _setup_procedural_stats() -> Character:
	previous_character = CharacterManager.current
	var character := Character.new()
	CharacterManager.current = character
	var level: ProcGenWorld = autofree(ProcGenWorld.new())
	procedural_stats_sheet = add_child_autofree(STATS_SHEET_SCENE.instantiate())
	level.player_stats_sheet = procedural_stats_sheet
	level._setup_character_stats()
	return character
