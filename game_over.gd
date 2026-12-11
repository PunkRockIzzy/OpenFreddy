extends Node

signal finished


func _on_blip_flash_animation_finished() -> void:
	$BlipFlash.hide()


func _on_static_sound_finished() -> void:
	$Static/AnimationPlayer.play("fade_out")


func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	$HoldTime.start()


func _on_hold_time_timeout() -> void:
	finished.emit()
