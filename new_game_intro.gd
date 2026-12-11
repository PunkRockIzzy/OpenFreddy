extends Node

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hold_timer: Timer = $HoldTimer

signal finished
signal faded_in


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_player.play("fade_in")


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			faded_in.emit()
			finished.emit()
	elif event.is_action_pressed("ui_accept"):
		faded_in.emit()
		finished.emit()


func _on_hold_timer_timeout() -> void:
	animation_player.play("fade_out")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"fade_in":
			hold_timer.start()
			faded_in.emit()
		"fade_out":
			finished.emit()
