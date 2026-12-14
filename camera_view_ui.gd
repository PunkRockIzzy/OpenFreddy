extends Control

@onready var map_label: Label = $Map/Label

signal map_button_pressed(camera_location: Global.Location)


func _ready() -> void:
	Global.input_device_changed.connect(_on_input_device_changed)


func get_location_button(location: Global.Location) -> TextureButton:
	match location:
		Global.Location.SHOW_STAGE:
			return $Map/Button1A
		
		Global.Location.DINING_AREA:
			return $Map/Button1B
		
		Global.Location.PIRATE_COVE:
			return $Map/Button1C
		
		Global.Location.WEST_HALL:
			return $Map/Button2A
		
		Global.Location.WEST_HALL_CORNER:
			return $Map/Button2B
		
		Global.Location.SUPPLY_CLOSET:
			return $Map/Button3
		
		Global.Location.EAST_HALL:
			return $Map/Button4A
		
		Global.Location.EAST_HALL_CORNER:
			return $Map/Button4B
		
		Global.Location.BACKSTAGE:
			return $Map/Button5
		
		Global.Location.KITCHEN:
			return $Map/Button6
		
		Global.Location.RESTROOMS:
			return $Map/Button7
	
	return null


func on_button_pressed(camera_location: Global.Location) -> void:
	map_label.text = Global.get_location_name(camera_location)
	map_button_pressed.emit(camera_location)


func on_button_focus_entered(button: TextureButton) -> void:
	if Global.current_input_device != Global.InputDevice.KBM:
		button.modulate.a8 = 128


func on_button_focus_exited(button: TextureButton) -> void:
	button.modulate.a8 = 255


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


func _on_button_1a_focus_entered() -> void:
	on_button_focus_entered($Map/Button1A)


func _on_button_1a_focus_exited() -> void:
	on_button_focus_exited($Map/Button1A)


func _on_button_1b_focus_entered() -> void:
	on_button_focus_entered($Map/Button1B)


func _on_button_1b_focus_exited() -> void:
	on_button_focus_exited($Map/Button1B)


func _on_button_1c_focus_entered() -> void:
	on_button_focus_entered($Map/Button1C)


func _on_button_1c_focus_exited() -> void:
	on_button_focus_exited($Map/Button1C)


func _on_button_2a_focus_entered() -> void:
	on_button_focus_entered($Map/Button2A)


func _on_button_2a_focus_exited() -> void:
	on_button_focus_exited($Map/Button2A)


func _on_button_2b_focus_entered() -> void:
	on_button_focus_entered($Map/Button2B)


func _on_button_2b_focus_exited() -> void:
	on_button_focus_exited($Map/Button2B)


func _on_button_3_focus_entered() -> void:
	on_button_focus_entered($Map/Button3)


func _on_button_3_focus_exited() -> void:
	on_button_focus_exited($Map/Button3)


func _on_button_4a_focus_entered() -> void:
	on_button_focus_entered($Map/Button4A)


func _on_button_4a_focus_exited() -> void:
	on_button_focus_exited($Map/Button4A)


func _on_button_4b_focus_entered() -> void:
	on_button_focus_entered($Map/Button4B)


func _on_button_4b_focus_exited() -> void:
	on_button_focus_exited($Map/Button4B)


func _on_button_5_focus_entered() -> void:
	on_button_focus_entered($Map/Button5)


func _on_button_5_focus_exited() -> void:
	on_button_focus_exited($Map/Button5)


func _on_button_6_focus_entered() -> void:
	on_button_focus_entered($Map/Button6)


func _on_button_6_focus_exited() -> void:
	on_button_focus_exited($Map/Button6)


func _on_button_7_focus_entered() -> void:
	on_button_focus_entered($Map/Button7)


func _on_button_7_focus_exited() -> void:
	on_button_focus_exited($Map/Button7)


func _on_input_device_changed() -> void:
	if Global.current_input_device == Global.InputDevice.KBM:
		return
	
	for button in $Map.get_children():
		if button is TextureButton:
			button.modulate.a8 = 255
