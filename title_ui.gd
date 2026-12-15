extends Control

@onready var new_game_button: Button = $MenuOptions/NewGameButton
@onready var continue_button: Button = $MenuOptions/ContinueButton
@onready var continue_night_container: HBoxContainer = $MenuOptions/ContinueButton/HBoxContainer
@onready var continue_night_number: Label = $MenuOptions/ContinueButton/HBoxContainer/NightNumber
@onready var night_six_button: Button = $MenuOptions/NightSixButton
@onready var custom_night_button: Button = $MenuOptions/CustomNightButton
@onready var cursor: Label = $Cursor

@onready var settings_panel_container: PanelContainer = $Settings

var master_bus_index: int:
	get:
		return AudioServer.get_bus_index("Master")

var grabbed_focus: bool = false

signal hovered_changed
signal new_game_pressed
signal continue_pressed
signal night_six_pressed
signal custom_night_pressed
signal deleted_save


func _ready() -> void:
	if Global.highest_night >= 5:
		night_six_button.show()
		$Stars/NightFive.show()
		
	if Global.highest_night >= 6:
		custom_night_button.show()
		$Stars/NightSix.show()
	
	if Global.beat_max_mode:
		$Stars/MaxMode.show()
	
	update_glyphs()
	Global.input_device_changed.connect(_on_input_device_changed)


func _process(_delta: float) -> void:
	# This has to run on the first frame and not during _ready.
	# For some reason if you focus the new game button during
	# _ready, and the player presses Confirm to skip the warning
	# screen, the new game button is instantly selected.
	# Hopefully I can eventually figure out a workaround.
	if Global.current_input_device != Global.InputDevice.KBM:
		if not grabbed_focus:
			new_game_button.grab_focus()
			grabbed_focus = true
	else:
		grabbed_focus = false
	
	update_controller_guide_visibility()
	
	update_settings()
	
	update_dev_cheat_input()


## Returns the descendant of the provided Control node that has UI focus.
## If no descendants have UI focus, returns null.
func get_focused_descendant(control: Control) -> Control:
	for child in control.get_children():
		if child is Control:
			if child.has_focus():
				return child
			
			var focused := get_focused_descendant(child)
			if focused != null:
				return focused
	
	return null

## Synchronizes the state of the settings widgets with the variables they control.
func update_settings() -> void:
	$SettingsToggleButton.button_pressed = settings_panel_container.visible
	
	# Close settings and set focus on game menu when cancel button pressed
	if Input.is_action_just_pressed("ui_cancel"):
		if get_focused_descendant($Settings) != null:
			$Settings.hide()
			new_game_button.grab_focus()
	
	if not settings_panel_container.visible:
		return
	
	# Update volume option + text
	$Settings/MarginContainer/MenuOptions/VolumeSlider/Slider.value = \
	AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Master"))
	
	$Settings/MarginContainer/MenuOptions/VolumeSlider/Counter.text = \
	str(int(roundf(AudioServer.get_bus_volume_linear(master_bus_index) * 100.0)))
	
	# Update FPS limit option + text
	$Settings/MarginContainer/MenuOptions/FPSLimitSlider/Slider.value = \
	float(Engine.max_fps)
	
	$Settings/MarginContainer/MenuOptions/FPSLimitSlider/Counter.text = \
	str(Engine.max_fps)
	
	# Update VSync option + text
	$Settings/MarginContainer/MenuOptions/VSyncToggle/CheckButton.button_pressed = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	if DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED:
		$Settings/MarginContainer/MenuOptions/VSyncToggle/State.text = "Off"
	else:
		$Settings/MarginContainer/MenuOptions/VSyncToggle/State.text = "On"
	
	var window = get_window()
	
	# Update fullscreen option + text
	if window.mode == Window.MODE_FULLSCREEN:
		$Settings/MarginContainer/MenuOptions/FullscreenToggle/CheckButton.button_pressed = true
		$Settings/MarginContainer/MenuOptions/FullscreenToggle/State.text = "On"
	else:
		$Settings/MarginContainer/MenuOptions/FullscreenToggle/CheckButton.button_pressed = false
		$Settings/MarginContainer/MenuOptions/FullscreenToggle/State.text = "Off"
	
	# Update show controller guides option + text
	if Global.show_controller_guides:
		$Settings/MarginContainer/MenuOptions/ShowControllerGuides/CheckButton.button_pressed = true
		$Settings/MarginContainer/MenuOptions/ShowControllerGuides/State.text = "On"
	else:
		$Settings/MarginContainer/MenuOptions/ShowControllerGuides/CheckButton.button_pressed = false
		$Settings/MarginContainer/MenuOptions/ShowControllerGuides/State.text = "Off"
	
	# Update texture filter option + text
	$Settings/MarginContainer/MenuOptions/TextureFilter/OptionButton.selected = window.canvas_item_default_texture_filter


## Sets the textures of controller guides to match the currently used controller.
func update_glyphs() -> void:
	match Global.current_input_device:
		Global.InputDevice.PAD_DUALSHOCK:
			$ControllerGuide/Confirm/TextureRect.texture = Global.DS4_GLYPHS["cross"]
			$ControllerGuide/Navigate/HBoxContainer/TextureRect.texture = Global.DS4_GLYPHS["dpad"]
			$ControllerGuide/Navigate/HBoxContainer/TextureRect2.texture = Global.DS4_GLYPHS["left_stick"]
		
		_:
			$ControllerGuide/Confirm/TextureRect.texture = Global.XBOX_GLYPHS["a"]
			$ControllerGuide/Navigate/HBoxContainer/TextureRect.texture = Global.XBOX_GLYPHS["dpad"]
			$ControllerGuide/Navigate/HBoxContainer/TextureRect2.texture = Global.XBOX_GLYPHS["left_stick"]


## Checks input actions related to dev cheats.
func update_dev_cheat_input() -> void:
	if Input.is_action_pressed("Dev Cheat Activate 1") \
	and Input.is_action_pressed("Dev Cheat Activate 2"):
		if Input.is_action_just_pressed("Dev Cheat Unlock Night Six"):
			Global.highest_night = 5
			night_six_button.show()
			$Stars/NightFive.show()
		elif Input.is_action_just_pressed("Dev Cheat Unlock Custom Night"):
			Global.highest_night = 6
			custom_night_button.show()
			$Stars/NightSix.show()


## Sets the visibility of controller guides depending on settings and user peripheral.
func update_controller_guide_visibility() -> void:
	if Global.show_controller_guides \
	and Global.current_input_device != Global.InputDevice.KBM:
		if not $ControllerGuide.visible:
			$ControllerGuide.show()
	else:
		if $ControllerGuide.visible:
			$ControllerGuide.hide()


func _on_new_game_button_mouse_entered() -> void:
	cursor.show()
	cursor.global_position.y = new_game_button.global_position.y
	
	hovered_changed.emit()


func _on_new_game_button_mouse_exited() -> void:
	cursor.hide()


func _on_new_game_button_pressed() -> void:
	new_game_pressed.emit()


func _on_continue_button_mouse_entered() -> void:
	cursor.show()
	cursor.global_position.y = continue_button.global_position.y
	
	continue_night_container.show()
	continue_night_number.text = str(mini(Global.night_number, 5))
	hovered_changed.emit()


func _on_continue_button_mouse_exited() -> void:
	cursor.hide()
	
	continue_night_container.hide()


func _on_continue_button_pressed() -> void:
	continue_pressed.emit()


func _on_night_six_button_mouse_entered() -> void:
	cursor.show()
	cursor.global_position.y = night_six_button.global_position.y
	hovered_changed.emit()


func _on_night_six_button_mouse_exited() -> void:
	cursor.hide()


func _on_night_six_button_pressed() -> void:
	night_six_pressed.emit()


func _on_custom_night_button_mouse_entered() -> void:
	cursor.show()
	cursor.global_position.y = custom_night_button.global_position.y
	hovered_changed.emit()


func _on_custom_night_button_mouse_exited() -> void:
	cursor.hide()


func _on_custom_night_button_pressed() -> void:
	custom_night_pressed.emit()


func _on_volume_slider_value_changed(value: float) -> void:
	if value <= 0.0:
		AudioServer.set_bus_mute(master_bus_index, true)
		AudioServer.set_bus_volume_linear(master_bus_index, value)
	else:
		AudioServer.set_bus_mute(master_bus_index, false)
		AudioServer.set_bus_volume_linear(master_bus_index, value)


func _on_settings_toggle_button_toggled(toggled_on: bool) -> void:
	settings_panel_container.visible = toggled_on


func _on_vsync_check_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _on_max_fps_slider_value_changed(value: float) -> void:
	Engine.max_fps = int(roundf(value))


func _on_fullscreen_check_button_toggled(toggled_on: bool) -> void:
	var window = get_window()
	
	if toggled_on:
		window.mode = Window.MODE_FULLSCREEN
	else:
		window.mode = Window.MODE_WINDOWED


func _on_option_button_item_selected(index: int) -> void:
	var window = get_window()
	
	window.canvas_item_default_texture_filter = index


func _on_delete_save_button_pressed() -> void:
	$ConfirmDialog.visible = true


func _on_confirm_dialog_confirmed() -> void:
	var save_data = SaveData.new()
	add_child(save_data)
	save_data.delete_data()
	save_data.load_game()
	save_data.queue_free()
	
	deleted_save.emit()


func _on_input_device_changed() -> void:
	update_glyphs()


func _on_confirm_dialog_canceled() -> void:
	$ConfirmDialog.visible = false


func _on_controller_guides_check_button_toggled(toggled_on: bool) -> void:
	Global.show_controller_guides = toggled_on
