class_name CharacterWidget
extends Control


@onready var name_label: Label = $VBoxContainer/NameLabel
@onready var health_meter_widget: HealthMeterWidget = $VBoxContainer/HBoxContainer/VBoxContainer/HealthMeterWidget
@onready var damage_label: Label = $VBoxContainer/HBoxContainer/VBoxContainer/DamageLabel
@onready var armor_label: Label = $VBoxContainer/HBoxContainer/VBoxContainer/ArmorLabel


func update_stats() -> void:
	var character: Character = CharacterManager.current
	var display_name  = character.display_name
	var hit_points = character.hit_points
	var max_hit_points = character.max_hit_points
	var damage = character.get_damage()
	var armor = character.get_armor()

	name_label.text = "Name: " + display_name
	health_meter_widget.update_health_ui(hit_points)
	health_meter_widget.update_max_health_ui(max_hit_points)
	damage_label.text = "Schaden: " + str(damage)
	armor_label.text = "Rüstung: " + str(armor)
