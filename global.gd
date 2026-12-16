extends Node

const DS4_GLYPHS: Dictionary[StringName, Texture2D] = {
	"cross": preload("res://Controller Glyphs/DS4/Cross.svg"),
	"circle": preload("res://Controller Glyphs/DS4/Circle.svg"),
	"square": preload("res://Controller Glyphs/DS4/Square.svg"),
	"triangle": preload("res://Controller Glyphs/DS4/Triangle.svg"),
	"dpad": preload("res://Controller Glyphs/DS4/DPad.svg"),
	"left_stick": preload("res://Controller Glyphs/DS4/LeftStick.svg"),
	"right_stick": preload("res://Controller Glyphs/DS4/RightStick.svg"),
	"l1": preload("res://Controller Glyphs/DS4/L1.svg"),
	"l2": preload("res://Controller Glyphs/DS4/L2.svg"),
	"r1": preload("res://Controller Glyphs/DS4/R1.svg"),
	"r2": preload("res://Controller Glyphs/DS4/R2.svg")
}

const XBOX_GLYPHS: Dictionary[StringName, Texture2D] = {
	"a": preload("res://Controller Glyphs/Xbox/A.svg"),
	"b": preload("res://Controller Glyphs/Xbox/B.svg"),
	"x": preload("res://Controller Glyphs/Xbox/X.svg"),
	"y": preload("res://Controller Glyphs/Xbox/Y.svg"),
	"dpad": preload("res://Controller Glyphs/Xbox/DPad.svg"),
	"left_stick": preload("res://Controller Glyphs/Xbox/LeftStick.svg"),
	"right_stick": preload("res://Controller Glyphs/Xbox/RightStick.svg"),
	"lb": preload("res://Controller Glyphs/Xbox/LB.svg"),
	"lt": preload("res://Controller Glyphs/Xbox/LT.svg"),
	"rb": preload("res://Controller Glyphs/Xbox/RB.svg"),
	"rt": preload("res://Controller Glyphs/Xbox/RT.svg")
}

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

enum InputDevice {
	KBM = 0,
	PAD_XBOX,
	PAD_DUALSHOCK,
	PAD_NINTENDO,
	PAD_GENERIC
}

var current_input_device: InputDevice:
	get:
		return current_input_device
	set(device):
		if current_input_device != device:
			current_input_device = device
			input_device_changed.emit()

var show_controller_guides: bool = true

var night_number: int = 1
var highest_night: int = 1
var beat_max_mode: bool = false

var power_left: int = 999

var bonnie: Bonnie = Bonnie.new()
var chica: Chica = Chica.new()
var foxy: Foxy = Foxy.new()
var freddy: Freddy = Freddy.new()

var golden_freddy_primed: bool = false		## True when GF poster can appear in W Hall Corner.
var golden_freddy_seen: bool = false		## True when player has seen GF poster.
var golden_freddy_appeared: bool = false	## True when GF sprite was made visible in Office.

signal input_device_changed


func _ready() -> void:
	current_input_device = InputDevice.KBM


func _input(event: InputEvent) -> void:
	if event is InputEventKey \
	or event is InputEventMouseButton \
	or event is InputEventMouseMotion:
		Global.current_input_device = Global.InputDevice.KBM
		
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventJoypadButton:
		var joypad_name: String = Input.get_joy_name(event.device).to_lower()
		
		if "playstation" in joypad_name \
		or "ps" in joypad_name \
		or "dualshock" in joypad_name \
		or "dualsense" in joypad_name:
			Global.current_input_device = Global.InputDevice.PAD_DUALSHOCK
		
		elif "xbox" in joypad_name \
		or "xinput" in joypad_name:
			Global.current_input_device = Global.InputDevice.PAD_XBOX
		
		elif "nintendo" in joypad_name:
			Global.current_input_device = Global.InputDevice.PAD_NINTENDO
		
		else:
			Global.current_input_device = Global.InputDevice.PAD_GENERIC
		
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func get_location_name(location: Location) -> String:
	match location:
		Location.SHOW_STAGE:
			return "Show Stage"
		
		Location.DINING_AREA:
			return "Dining Area"
		
		Location.PIRATE_COVE:
			return "Pirate Cove"
		
		Location.WEST_HALL:
			return "West Hall"
		
		Location.WEST_HALL_CORNER:
			return "W. Hall Corner"
		
		Location.SUPPLY_CLOSET:
			return "Supply Closet"
		
		Location.EAST_HALL:
			return "East Hall"
		
		Location.EAST_HALL_CORNER:
			return "E. Hall Corner"
		
		Location.BACKSTAGE:
			return "Backstage"
		
		Location.KITCHEN:
			return "Kitchen"
		
		Location.RESTROOMS:
			return "Restrooms"
		
	return ""
