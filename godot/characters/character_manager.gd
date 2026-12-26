extends Node


const DEFAULT_CHARACTER_ID: String = "000"
const DEFAULT_CHARACTER_NAME: String = "Steve"
const RPG_CHARACTER_ID: String = "rpg_default"
const RPG_CHARACTER_NAME: String = "Spieler"
const RPG_STARTING_WEAPON: WeaponResource = preload("res://procedural/items/weapon_knife.tres")

var current: Character


func _ready() -> void:
	var character := Character.new()
	character.id = DEFAULT_CHARACTER_ID
	character.display_name = DEFAULT_CHARACTER_NAME
	character.portrait_id = DEFAULT_CHARACTER_ID
	current = character


func start_rpg_character() -> void:
	current = _create_rpg_character()


func _create_rpg_character() -> Character:
	var character := Character.new()
	character.display_name = RPG_CHARACTER_NAME
	character.portrait_id = DEFAULT_CHARACTER_ID
	character.inventory.equip_weapon(RPG_STARTING_WEAPON)
	character.id = RPG_CHARACTER_ID
	return character
