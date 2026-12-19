class_name Foxy
extends RefCounted

const AI_LEVELS: Array[int] = [0, 1, 2, 6, 5, 6]

enum State {
	HIDING = 0,
	PEEKING,
	READY,
	LEFT
}

@export_range(0, 20) var ai_level: int = 0

var current_state: State = State.HIDING:
	get:
		return current_state
	set(state):
		current_state = state
		state_changed.emit(state)

var camera_stall_time: float = 0.0

signal state_changed(state: State)

func movement_check() -> bool:
	if camera_stall_time > 0.0:
		return false
	
	return randi_range(1, 20) <= ai_level

func attempt_movement() -> void:
	set_state((current_state + 1) as State)


func set_state(state: State) -> void:
	current_state = state
