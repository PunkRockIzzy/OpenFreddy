extends Control

@export var map_label_textures: Dictionary[Global.Location, Texture2D]

@onready var map_label: TextureRect = $Map/Label

signal map_button_pressed(camera_location: Global.Location)


func on_button_pressed(camera_location: Global.Location) -> void:
	map_label.texture = map_label_textures[camera_location]
	map_button_pressed.emit(camera_location)


func _on_button_1a_pressed() -> void:
	on_button_pressed(Global.Location.SHOW_STAGE)


func _on_button_1b_pressed() -> void:
	on_button_pressed(Global.Location.DINING_AREA)


func _on_button_1c_pressed() -> void:
	on_button_pressed(Global.Location.PIRATE_COVE)


func _on_button_2a_pressed() -> void:
	on_button_pressed(Global.Location.WEST_HALL)


func _on_button_2b_pressed() -> void:
	on_button_pressed(Global.Location.WEST_HALL_CORNER)


func _on_button_3_pressed() -> void:
	on_button_pressed(Global.Location.SUPPLY_CLOSET)


func _on_button_4a_pressed() -> void:
	on_button_pressed(Global.Location.EAST_HALL)


func _on_button_4b_pressed() -> void:
	on_button_pressed(Global.Location.EAST_HALL_CORNER)


func _on_button_5_pressed() -> void:
	on_button_pressed(Global.Location.BACKSTAGE)


func _on_button_6_pressed() -> void:
	on_button_pressed(Global.Location.KITCHEN)


func _on_button_7_pressed() -> void:
	on_button_pressed(Global.Location.RESTROOMS)
