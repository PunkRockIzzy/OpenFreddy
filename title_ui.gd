extends Control

@onready var new_game_button: Button = $MenuOptions/NewGameButton
@onready var continue_button: Button = $MenuOptions/ContinueButton
@onready var continue_night_container: HBoxContainer = $MenuOptions/ContinueButton/HBoxContainer
@onready var continue_night_number: Label = $MenuOptions/ContinueButton/HBoxContainer/NightNumber
@onready var night_six_button: Button = $MenuOptions/NightSixButton
@onready var custom_night_button: Button = $MenuOptions/CustomNightButton
@onready var cursor: Label = $Cursor

@onready var settings_ui: Control = $SettingsUI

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
	
	update_dev_cheat_input()


## Sets the textures of controller guides to match the currently used gamepad.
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


func _on_settings_toggle_button_toggled(toggled_on: bool) -> void:
	settings_ui.visible = toggled_on


func _on_input_device_changed() -> void:
	update_glyphs()


func _on_settings_ui_deleted_save() -> void:
	deleted_save.emit()
