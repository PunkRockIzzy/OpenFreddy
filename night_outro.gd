extends Node

@onready var animation_player: AnimationPlayer = $AnimationPlayer

signal faded_in
signal finished


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"fade_in":
			animation_player.play("scroll")
			faded_in.emit()
		"fade_out":
			finished.emit()
		"scroll":
			$Yay.play()
			$HoldTime.start()


func _on_hold_time_timeout() -> void:
	animation_player.play("fade_out")
