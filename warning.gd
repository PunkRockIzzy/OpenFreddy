extends Control

signal finished


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") \
	or (event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT):
		finished.emit()


func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	finished.emit()
