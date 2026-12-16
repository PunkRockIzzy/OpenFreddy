extends Control

@export var digit_textures: Array[Texture2D]

@onready var freddy_ai_counter = $HBoxContainer/Freddy/HBoxContainer/AILevelCounter
@onready var bonnie_ai_counter = $HBoxContainer/Bonnie/HBoxContainer/AILevelCounter
@onready var chica_ai_counter = $HBoxContainer/Chica/HBoxContainer/AILevelCounter
@onready var foxy_ai_counter = $HBoxContainer/Foxy/HBoxContainer/AILevelCounter

var grabbed_focus: bool = false

signal faded_in(my_node: Node)
signal start_game
signal return_to_title
signal easter_egg


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.freddy.ai_level = 1
	Global.bonnie.ai_level = 3
	Global.chica.ai_level = 3
	Global.foxy.ai_level = 1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Global.current_input_device != Global.InputDevice.KBM:
		if not grabbed_focus:
			$BackButton.grab_focus()
			grabbed_focus = true
	else:
		grabbed_focus = false
	
	update_ai_level_counters()


func get_sound() -> Node:
	return $Sound


func update_ai_level_counters() -> void:
	freddy_ai_counter.text = str(Global.freddy.ai_level)
	bonnie_ai_counter.text = str(Global.bonnie.ai_level)
	chica_ai_counter.text = str(Global.chica.ai_level)
	foxy_ai_counter.text = str(Global.foxy.ai_level)


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_in":
		faded_in.emit()


func _on_freddy_decrease_button_pressed() -> void:
	Global.freddy.ai_level = maxi(Global.freddy.ai_level - 1, 0)


func _on_freddy_increase_button_pressed() -> void:
	Global.freddy.ai_level = mini(Global.freddy.ai_level + 1, 20)


func _on_bonnie_decrease_button_pressed() -> void:
	Global.bonnie.ai_level = maxi(Global.bonnie.ai_level - 1, 0)


func _on_bonnie_increase_button_pressed() -> void:
	Global.bonnie.ai_level = mini(Global.bonnie.ai_level + 1, 20)


func _on_chica_decrease_button_pressed() -> void:
	Global.chica.ai_level = maxi(Global.chica.ai_level - 1, 0)


func _on_chica_increase_button_pressed() -> void:
	Global.chica.ai_level = mini(Global.chica.ai_level + 1, 20)


func _on_foxy_decrease_button_pressed() -> void:
	Global.foxy.ai_level = maxi(Global.foxy.ai_level - 1, 0)


func _on_foxy_increase_button_pressed() -> void:
	Global.foxy.ai_level = mini(Global.foxy.ai_level + 1, 20)


func _on_ready_button_pressed() -> void:
	if Global.freddy.ai_level == 1 \
	and Global.bonnie.ai_level == 9 \
	and Global.chica.ai_level == 8 \
	and Global.foxy.ai_level == 7:
		easter_egg.emit()
	else:
		start_game.emit()


func _on_back_button_pressed() -> void:
	return_to_title.emit()
