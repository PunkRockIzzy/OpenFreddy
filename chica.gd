class_name Chica
extends RefCounted

const MOVEMENT_GRAPH: Dictionary = {
	Global.Location.SHOW_STAGE: [
		Global.Location.DINING_AREA
	],
	
	Global.Location.DINING_AREA: [
		Global.Location.RESTROOMS,
		Global.Location.KITCHEN
	],
	
	Global.Location.RESTROOMS: [
		Global.Location.KITCHEN,
		Global.Location.EAST_HALL
	],
	
	Global.Location.KITCHEN: [
		Global.Location.RESTROOMS,
		Global.Location.EAST_HALL
	],
	
	Global.Location.EAST_HALL: [
		Global.Location.DINING_AREA,
		Global.Location.EAST_HALL_CORNER
	],
	
	Global.Location.EAST_HALL_CORNER: [
		Global.Location.EAST_HALL,
		Global.Location.RIGHT_DOOR
	]
}

const AI_LEVELS: Array[int] = [0, 1, 5, 4, 7, 12]

@export_range(0, 20) var ai_level: int = 0

var current_location: Global.Location = Global.Location.SHOW_STAGE:
	get:
		return current_location
	set(new_location):
		if current_location == new_location:
			return
		
		var old_location = current_location
		current_location = new_location
		location_changed.emit(new_location, old_location)

signal location_changed(new_location: Global.Location, old_location: Global.Location)


func movement_check() -> bool:
	return randi_range(1, 20) <= ai_level


func attempt_movement() -> void:
	if not MOVEMENT_GRAPH.has(current_location):
		return
	
	var possible_moves: Array = MOVEMENT_GRAPH[current_location]
	
	if possible_moves.is_empty():
		return
	
	change_location(possible_moves.pick_random())


func change_location(new_location: Global.Location) -> void:
	current_location = new_location
