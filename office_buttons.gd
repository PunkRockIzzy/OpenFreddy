class_name OfficeButton
extends AnimatedSprite2D

@onready var door_button: Area2D = $DoorButton
@onready var light_button: Area2D = $LightButton

var hovering_door: bool = false
var hovering_light: bool = false

signal door_pressed
signal light_pressed


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT \
		and event.is_pressed():
			if hovering_door:
				door_pressed.emit()
			elif hovering_light:
				light_pressed.emit()


func update_sprite(door_active: bool, light_active: bool) -> void:
	if door_active and light_active:
		frame = 3
	elif light_active:
		frame = 2
	elif door_active:
		frame = 1
	else:
		frame = 0


func _on_door_button_mouse_entered() -> void:
	hovering_door = true


func _on_door_button_mouse_exited() -> void:
	hovering_door = false


func _on_light_button_mouse_entered() -> void:
	hovering_light = true


func _on_light_button_mouse_exited() -> void:
	hovering_light = false
