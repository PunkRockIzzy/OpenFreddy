extends Node

@onready var blip_flash: AnimatedSprite2D = $BlipFlash
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var next_scene_delay: Timer = $NextSceneDelay
@onready var blip_snd: AudioStreamPlayer = $BlipSound
@onready var night_label: Label = $VBoxContainer/Night

signal finished


func _ready() -> void:
	match Global.night_number:
		1:
			night_label.text = "1st Night"
		2:
			night_label.text = "2nd Night"
		3:
			night_label.text = "3rd Night"
		_:
			night_label.text = str(Global.night_number, "th Night")
	
	blip_snd.play()


func _on_blip_flash_animation_finished() -> void:
	blip_flash.hide()


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"fade_out":
			next_scene_delay.start()


func _on_hold_time_timeout() -> void:
	animation_player.play("fade_out")


func _on_next_scene_delay_timeout() -> void:
	finished.emit()
