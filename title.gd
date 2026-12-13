extends Node2D

@onready var freddy: AnimatedSprite2D = $Freddy
@onready var static_sprite: AnimatedSprite2D = $Static
@onready var blip_flash: AnimatedSprite2D = $BlipFlash
@onready var ui: Control = $UIOverlay/TitleUI

@onready var music: AudioStreamPlayer = $Sound/Music
@onready var static_sound: AudioStreamPlayer = $Sound/Static
@onready var select_sound: AudioStreamPlayer = $Sound/Select

signal new_game_pressed
signal continue_pressed
signal night_six_pressed
signal custom_night_pressed
signal deleted_save


func _ready() -> void:
	music.play()
	static_sound.play()


func _process(_delta: float) -> void:
	pass


func get_sound() -> Node:
	return $Sound


func _on_music_finished() -> void:
	music.play()
	static_sound.play()


func _on_freddy_twitch_interval_timeout() -> void:
	var random: int = randi_range(0, 99)
	
	if random < 97:
		freddy.frame = 0
	elif random == 97:
		freddy.frame = 1
	elif random == 98:
		freddy.frame = 2
	elif random == 99:
		freddy.frame = 3


func _on_freddy_alpha_interval_timeout() -> void:
	freddy.self_modulate.a8 = randi_range(0, 249)


func _on_static_alpha_interval_timeout() -> void:
	static_sprite.self_modulate.a8 = randi_range(0, 99) + 100


func _on_title_ui_new_game_pressed() -> void:
	$UIOverlay/TitleUI/AnimationPlayer.play("fade_out")
	new_game_pressed.emit()


func _on_title_ui_continue_pressed() -> void:
	$UIOverlay/TitleUI/AnimationPlayer.play("fade_out")
	continue_pressed.emit()


func _on_title_ui_night_six_pressed() -> void:
	$UIOverlay/TitleUI/AnimationPlayer.play("fade_out")
	night_six_pressed.emit()


func _on_title_ui_custom_night_pressed() -> void:
	$UIOverlay/TitleUI/AnimationPlayer.play("fade_out")
	custom_night_pressed.emit()


func _on_blip_flash_alpha_interval_timeout() -> void:
	blip_flash.self_modulate.a8 = randi_range(0, 99) + 100


func _on_blip_flash_show_interval_timeout() -> void:
	if randi_range(0, 2) == 1:
		blip_flash.show()
	else:
		blip_flash.hide()


func _on_title_ui_hovered_changed() -> void:
	if not is_node_ready():
		await ready
	
	select_sound.play()


func _on_title_ui_deleted_save() -> void:
	deleted_save.emit()
