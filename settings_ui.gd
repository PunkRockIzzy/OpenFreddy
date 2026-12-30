extends Control

@onready var volume_slider: HSlider \
= $PanelContainer/MarginContainer/MenuOptions/Volume/Slider
@onready var volume_value_text: Label \
= $PanelContainer/MarginContainer/MenuOptions/Volume/ValueText

@onready var fps_limit_slider: HSlider \
= $PanelContainer/MarginContainer/MenuOptions/FPSLimit/Slider
@onready var fps_limit_value_text: Label \
= $PanelContainer/MarginContainer/MenuOptions/FPSLimit/ValueText

@onready var vsync_check_button: CheckButton \
= $PanelContainer/MarginContainer/MenuOptions/VSync/CheckButton
@onready var vsync_value_text: Label \
= $PanelContainer/MarginContainer/MenuOptions/VSync/ValueText

@onready var fullscreen_check_button: CheckButton \
= $PanelContainer/MarginContainer/MenuOptions/Fullscreen/CheckButton
@onready var fullscreen_value_text: Label \
= $PanelContainer/MarginContainer/MenuOptions/Fullscreen/ValueText

@onready var gamepad_guides_check_button: CheckButton \
= $PanelContainer/MarginContainer/MenuOptions/ShowGamepadGuides/CheckButton
@onready var gamepad_guides_value_text: Label \
= $PanelContainer/MarginContainer/MenuOptions/ShowGamepadGuides/ValueText

@onready var texture_filter_option: OptionButton \
= $PanelContainer/MarginContainer/MenuOptions/TextureFilter/OptionButton

@onready var delete_save_confirm_dialog: ConfirmationDialog \
= $DeleteSaveConfirmDialog

var master_bus_index: int:
	get:
		return AudioServer.get_bus_index("Master")

var window: Window:
	get:
		return get_window()

var is_vsync_on: bool:
	get:
		return \
		DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED

var is_window_fullscreen: bool:
	get:
		return window.mode in [
			Window.MODE_FULLSCREEN,
			Window.MODE_EXCLUSIVE_FULLSCREEN
		]

signal deleted_save


func _ready() -> void:
	sync_controls()
	update_value_text()


func _process(_delta: float) -> void:
	if not visible:
		return
	
	sync_controls()
	update_value_text()


func sync_controls() -> void:
	volume_slider.value = AudioServer.get_bus_volume_linear(master_bus_index)

	fps_limit_slider.value = float(Engine.max_fps)

	vsync_check_button.button_pressed = is_vsync_on

	fullscreen_check_button.button_pressed = is_window_fullscreen

	gamepad_guides_check_button.button_pressed = Global.show_controller_guides
	
	if window.canvas_item_default_texture_filter \
	== Window.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR:
		texture_filter_option.selected = 1
	else:
		texture_filter_option.selected = 0


func update_value_text() -> void:
	volume_value_text.text = str(int(roundf(volume_slider.value * 100.0)))

	fps_limit_value_text.text = str(int(roundf(fps_limit_slider.value)))

	if vsync_check_button.button_pressed:
		vsync_value_text.text = "On"
	else:
		vsync_value_text.text = "Off"
	
	if fullscreen_check_button.button_pressed:
		fullscreen_value_text.text = "On"
	else:
		fullscreen_value_text.text = "Off"
	
	if gamepad_guides_check_button.button_pressed:
		gamepad_guides_value_text.text = "On"
	else:
		gamepad_guides_value_text.text = "Off"


func _on_volume_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(master_bus_index, value)


func _on_fps_limit_slider_value_changed(value: float) -> void:
	Engine.max_fps = int(roundf(value))


func _on_vsync_check_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _on_fullscreen_check_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		window.mode = Window.MODE_FULLSCREEN
	else:
		window.mode = Window.MODE_WINDOWED


func _on_gamepad_guide_check_button_toggled(toggled_on: bool) -> void:
	Global.show_controller_guides = toggled_on


func _on_texture_filter_option_button_item_selected(index: int) -> void:
	match index:
		0:
			window.canvas_item_default_texture_filter \
			= Window.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		
		_:
			window.canvas_item_default_texture_filter \
			= Window.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR


func _on_delete_save_button_pressed() -> void:
	delete_save_confirm_dialog.visible = true


func _on_delete_save_confirm_dialog_confirmed() -> void:
	var save_data = SaveData.new()
	add_child(save_data)
	save_data.delete_data()
	save_data.load_game()
	save_data.queue_free()
	
	deleted_save.emit()


func _on_delete_save_confirm_dialog_canceled() -> void:
	delete_save_confirm_dialog.visible = false
