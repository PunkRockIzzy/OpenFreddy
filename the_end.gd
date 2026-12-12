extends Node2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var hold_time: Timer = $HoldTime

signal faded_in
signal finished


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"fade_in":
			hold_time.start()
			faded_in.emit()
		
		"fade_out":
			finished.emit()


func _on_hold_time_timeout() -> void:
	anim_player.play("fade_out")
