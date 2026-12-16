class_name Office
extends Node2D

const CAM_MAX_SPEED: float = 800.0
const LIGHT_FLICKER_INTERVAL: float = 0.02
const FREDDY_FLICKER_INTERVAL: float = 0.03

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var sprite_animation: AnimationPlayer = $Sprite/AnimationPlayer
@onready var camera: Camera2D = $Camera
@onready var left_buttons: OfficeButton = $LeftButtons
@onready var right_buttons: OfficeButton = $RightButtons
@onready var left_door: AnimatedSprite2D = $LeftDoor
@onready var right_door: AnimatedSprite2D = $RightDoor

@onready var left_light_snd: AudioStreamPlayer2D = $Sound/LeftLightBuzz
@onready var right_light_snd: AudioStreamPlayer2D = $Sound/RightLightBuzz
@onready var left_door_snd: AudioStreamPlayer2D = $Sound/LeftDoor
@onready var right_door_snd: AudioStreamPlayer2D = $Sound/RightDoor
@onready var stinger_snd: AudioStreamPlayer = $Sound/Stinger
@onready var error_snd: AudioStreamPlayer = $Sound/Error
@onready var freddy_music_box_snd: AudioStreamPlayer2D = $Sound/FreddyMusicBox

var cam_dir: float = 0.0

var left_door_active: bool = false
var right_door_active: bool = false

var power_out: bool = false

var bonnie_at_door: bool:
	get:
		return Global.bonnie.current_location == Global.Location.LEFT_DOOR

var bonnie_inside: bool:
	get:
		return Global.bonnie.current_location == Global.Location.OFFICE

var chica_at_door: bool:
	get:
		return Global.chica.current_location == Global.Location.RIGHT_DOOR

var chica_inside: bool:
	get:
		return Global.chica.current_location == Global.Location.OFFICE

var freddy_inside: bool:
	get:
		return Global.freddy.current_location == Global.Location.OFFICE

var bonnie_play_stinger: bool = false
var chica_play_stinger: bool = false

enum LightActive {
	NONE,
	LEFT,
	RIGHT
}

var light_active: LightActive = LightActive.NONE

var light_flicker_timer: float = 0.0

var freddy_flicker_timer: float = 0.0
var freddy_flicker_length: float = 0.0

var freddy_appeared: bool = false
var freddy_finished_playing: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.bonnie.location_changed.connect(_on_bonnie_location_changed)
	Global.chica.location_changed.connect(_on_chica_location_changed)
	sprite.animation = "default"
	left_door.frame = 0
	right_door.frame = 0
	
	left_light_snd.volume_linear = 0.0
	left_light_snd.play()
	
	right_light_snd.volume_linear = 0.0
	right_light_snd.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not visible:
		return
	
	if Input.is_action_just_pressed("Left Door"):
		_on_left_buttons_door_pressed()
	
	if Input.is_action_just_pressed("Left Light"):
		_on_left_buttons_light_pressed()
	
	if Input.is_action_just_pressed("Right Door"):
		_on_right_buttons_door_pressed()
	
	if Input.is_action_just_pressed("Right Light"):
		_on_right_buttons_light_pressed()
	
	update_camera(delta)
	
	light_flicker_timer += delta
	
	if not power_out:
		update_sound()
	elif freddy_appeared and not freddy_finished_playing:
		freddy_flicker_timer += delta
		
		if freddy_flicker_timer >= FREDDY_FLICKER_INTERVAL:
			freddy_flicker_timer -= FREDDY_FLICKER_INTERVAL
			
			if randi_range(1, 10) == 1:
				sprite.frame = 0
			else:
				sprite.frame = 1
	
	
	if light_flicker_timer >= LIGHT_FLICKER_INTERVAL:
		light_flicker_timer -= LIGHT_FLICKER_INTERVAL
		
		if light_active != LightActive.NONE:
			if randi_range(1, 10) == 1:
				sprite.animation = "default"
			else:
				update_sprite()


func update_camera(delta: float) -> void:
	if Global.current_input_device == Global.InputDevice.KBM:
		var viewport_width: float = get_viewport().get_visible_rect().size.x
		var mouse_x: float = get_viewport().get_mouse_position().x
		
		var third: float = viewport_width / 3.0
		
		if mouse_x < third:
			cam_dir = -((third - mouse_x) / third)
		elif mouse_x > third * 2.0:
			cam_dir = (mouse_x - third * 2.0) / third
		else:
			cam_dir = 0.0
		
		cam_dir = clampf(cam_dir, -1.0, 1.0)
	else:
		cam_dir = Input.get_axis("Camera Left", "Camera Right")
		cam_dir = clampf(cam_dir, -1.0, 1.0)
	
	camera.position.x += CAM_MAX_SPEED * cam_dir * delta
	camera.position.x = clampf(camera.position.x, -160.0, 160.0)


func update_sound() -> void:
	if sprite.animation == "left_light":
		left_light_snd.volume_linear = 1.0
	else:
		left_light_snd.volume_linear = 0.0
	
	if sprite.animation == "right_light":
		right_light_snd.volume_linear = 1.0
	else:
		right_light_snd.volume_linear = 0.0


func update_sprite() -> void:
	match light_active:
		LightActive.LEFT:
			sprite.animation = "left_light"
			if bonnie_at_door:
				sprite.frame = 1
				if bonnie_play_stinger:
					stinger_snd.play()
					bonnie_play_stinger = false
			else:
				sprite.frame = 0
			
			return
		
		LightActive.RIGHT:
			sprite.animation = "right_light"
			if chica_at_door:
				sprite.frame = 1
				if chica_play_stinger:
					stinger_snd.play()
					chica_play_stinger = false
			else:
				sprite.frame = 0
			
			return
	
	sprite.animation = "default"


func update_button_sprites() -> void:
	left_buttons.update_sprite(left_door_active, light_active == LightActive.LEFT)
	right_buttons.update_sprite(right_door_active, light_active == LightActive.RIGHT)


func _on_left_buttons_door_pressed() -> void:
	if left_door.is_playing():
		return
	
	if bonnie_inside:
		error_snd.play()
		return
	
	left_door_active = not left_door_active
	
	if left_door_active:
		left_door.play("default")
	else:
		left_door.play("default", -1.0, true)
	
	left_door_snd.play()
	
	update_button_sprites()


func _on_left_buttons_light_pressed() -> void:
	if bonnie_inside:
		error_snd.play()
		return
	
	if light_active == LightActive.LEFT:
		light_active = LightActive.NONE
	else:
		light_active = LightActive.LEFT
	
	update_sprite()
	update_button_sprites()


func _on_right_buttons_door_pressed() -> void:
	if right_door.is_playing():
		return
	
	right_door_active = not right_door_active
	
	if right_door_active:
		right_door.play("default")
	else:
		right_door.play("default", -1.0, true)
	
	right_door_snd.play()
	
	update_button_sprites()


func _on_right_buttons_light_pressed() -> void:
	if light_active == LightActive.RIGHT:
		light_active = LightActive.NONE
	else:
		light_active = LightActive.RIGHT
	update_sprite()
	update_button_sprites()


func _on_boop_button_pressed() -> void:
	$Sound/Boop.play()


func _on_bonnie_location_changed(_new_location: Global.Location, _old_location: Global.Location) -> void:
	if bonnie_at_door:
		bonnie_play_stinger = true
		update_sprite()
		return
	elif bonnie_inside:
		if light_active == LightActive.LEFT:
			light_active = LightActive.NONE
	
	bonnie_play_stinger = false
	
	update_sprite()
	update_button_sprites()


func _on_chica_location_changed(_new_location: Global.Location, _old_location: Global.Location):
	if chica_at_door:
		chica_play_stinger = true
		update_sprite()
		return
	elif chica_inside:
		if light_active == LightActive.RIGHT:
			light_active = LightActive.NONE
	
	chica_play_stinger = false
	
	update_sprite()
	update_button_sprites()


func _on_visibility_changed() -> void:
	if not visible:
		light_active = LightActive.NONE
		update_sprite()
		update_button_sprites()


func _on_game_power_ran_out() -> void:
	power_out = true
	
	if left_door_active:
		left_door.play("default", -1.0, true)
		left_door_snd.play()
		left_door_active = false
	
	if right_door_active:
		right_door.play("default", -1.0, true)
		right_door_snd.play()
		right_door_active = false
	
	if light_active != LightActive.NONE:
		light_active = LightActive.NONE
	
	update_button_sprites()
	
	left_buttons.door_button.hide()
	left_buttons.light_button.hide()
	right_buttons.door_button.hide()
	right_buttons.light_button.hide()
	
	$Sprite/Fan.hide()
	
	left_light_snd.stop()
	right_light_snd.stop()

	sprite.animation = "power_out"


func _on_game_freddy_power_out_appear() -> void:
	freddy_appeared = true
	freddy_music_box_snd.play()


func _on_game_freddy_power_out_musicbox_done() -> void:
	freddy_finished_playing = true
	
	left_light_snd.play()
	right_light_snd.play()
	sprite_animation.play("blackout")
	freddy_music_box_snd.stop()
	
	left_buttons.hide()
	right_buttons.hide()
