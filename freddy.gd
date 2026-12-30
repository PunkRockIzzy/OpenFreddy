class_name Freddy
extends RefCounted

const AI_LEVELS = [0, 0, 1, 1, 3, 4]

const MOVEMENT_GRAPH: Dictionary = {
	Global.Location.SHOW_STAGE: Global.Location.DINING_AREA,
	Global.Location.DINING_AREA: Global.Location.RESTROOMS,
	Global.Location.RESTROOMS: Global.Location.KITCHEN,
	Global.Location.KITCHEN: Global.Location.EAST_HALL,
	Global.Location.EAST_HALL: Global.Location.EAST_HALL_CORNER
}

const STALL_TIMES: Array[float] = [
	16.667,
	15.0,	# AI level 1
	13.333,
	11.667,
	10.0,
	8.333,
	6.667,
	5.0,
	3.333,
	1.667
	# 10+ no camera stall
]

@export_range(0, 20) var ai_level = 0

var current_location: Global.Location = Global.Location.SHOW_STAGE:
	get:
		return current_location
	set(new_location):
		if current_location == new_location:
			return
		
		var old_location = current_location
		current_location = new_location
		location_changed.emit(new_location, old_location)

var camera_stall_time: float = 0.0

signal location_changed(new_location: Global.Location, old_location: Global.Location)


func movement_check() -> bool:
	return randi_range(1, 20) <= ai_level


func attempt_movement() -> void:
	if not MOVEMENT_GRAPH.has(current_location):
		return
	
	change_location(MOVEMENT_GRAPH[current_location])


func change_location(location: Global.Location) -> void:
	var old_location: Global.Location = current_location
	current_location = location
	location_changed.emit(current_location, old_location)
