class_name SaveData
extends Node

const SAVE_PATH: String = "user://freddy.cfg"

func save_game() -> void:
	var config := ConfigFile.new()
	var window := get_window();
	
	config.set_value("freddy", "night_number", Global.night_number)
	config.set_value("freddy", "highest_night", Global.highest_night)
	config.set_value("freddy", "beat_max_mode", Global.beat_max_mode)
	config.set_value("freddy", "fullscreen", window.mode == Window.MODE_FULLSCREEN)
	config.set_value("freddy", "max_fps", Engine.max_fps)
	config.set_value("freddy", "vsync", DisplayServer.window_get_vsync_mode())
	config.set_value("freddy", "volume", AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Master")))
	config.set_value("freddy", "texture_filter", window.canvas_item_default_texture_filter)
	config.set_value("freddy", "show_controller_guides", Global.show_controller_guides)
	
	var error := config.save(SAVE_PATH)
	
	if error != OK:
		push_error("Failed to save game: ", error)


func load_game() -> void:
	var config := ConfigFile.new()
	var window := get_window()
	
	var _error := config.load(SAVE_PATH)
	
	Global.night_number = config.get_value("freddy", "night_number", 1)
	Global.highest_night = config.get_value("freddy", "highest_night", 1)
	Global.beat_max_mode = config.get_value("freddy", "beat_max_mode", false)
	
	if config.get_value("freddy", "fullscreen", true):
		window.mode = Window.MODE_FULLSCREEN
	else:
		window.mode = Window.MODE_WINDOWED
	
	Engine.max_fps = config.get_value("freddy", "max_fps", 60)
	DisplayServer.window_set_vsync_mode(config.get_value("freddy", "vsync", DisplayServer.VSYNC_ENABLED))
	
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), config.get_value("freddy", "volume", 1.0))
	
	window.canvas_item_default_texture_filter = config.get_value("freddy", "texture_filter", window.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
	
	Global.show_controller_guides = config.get_value("freddy", "show_controller_guides", true)


func delete_data() -> void:
	var dir_access = DirAccess.open("user://.")

	dir_access.remove("freddy.cfg")
