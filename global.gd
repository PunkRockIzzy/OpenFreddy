extends Node

enum Location {
	SHOW_STAGE,
	DINING_AREA,
	PIRATE_COVE,
	WEST_HALL,
	WEST_HALL_CORNER,
	SUPPLY_CLOSET,
	EAST_HALL,
	EAST_HALL_CORNER,
	BACKSTAGE,
	KITCHEN,
	RESTROOMS,
	LEFT_DOOR,
	RIGHT_DOOR,
	OFFICE
}

var night_number: int = 1
var highest_night: int = 1
var beat_max_mode: bool = false

var power_left: int = 999

var bonnie: Bonnie = Bonnie.new()
var chica: Chica = Chica.new()
var foxy: Foxy = Foxy.new()
var freddy: Freddy = Freddy.new()
