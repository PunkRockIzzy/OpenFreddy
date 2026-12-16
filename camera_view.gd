class_name CameraView
extends Node2D

@export var cut_feed_sounds: Array[AudioStreamWAV]

const CAM_SPEED: float = 100.0
const WEST_HALL_FLICKER_INTERVAL: float = 0.04

const CAM_FEED_ANIMS: Dictionary[Global.Location, StringName] = {
	Global.Location.SHOW_STAGE: &"1a",
	Global.Location.DINING_AREA: &"1b",
	Global.Location.PIRATE_COVE: &"1c",
	Global.Location.WEST_HALL: &"2a",
	Global.Location.WEST_HALL_CORNER: &"2b",
	Global.Location.SUPPLY_CLOSET: &"3",
	Global.Location.EAST_HALL: &"4a",
	Global.Location.EAST_HALL_CORNER: &"4b",
	Global.Location.BACKSTAGE: &"5",
	Global.Location.KITCHEN: &"6",
	Global.Location.RESTROOMS: &"7"
}

enum ShowStageFrames {
	ALL = 0,
	FREDDY_AND_CHICA,
	FREDDY_AND_BONNIE,
	FREDDY_ONLY,
	FREDDY_LOOKING,
	NONE
}

enum DiningAreaFrames {
	NONE = 0,
	BONNIE_1,
	BONNIE_2,
	CHICA_1,
	CHICA_2,
	FREDDY
}

enum PirateCoveFrames {
	STATE_HIDING = 0,
	STATE_PEEKING,
	STATE_READY,
	STATE_LEFT,
	STATE_LEFT_ITSME
}

enum WestHallFrames {
	LIGHT_OFF = 0,
	LIGHT_ON_NONE,
	LIGHT_ON_BONNIE
}

enum WestHallCornerFrames {
	NONE = 0,
	BONNIE_1,
	BONNIE_2,
	BONNIE_3,
	NONE_CREEPY,
	NONE_GOLDEN_FREDDY
}

enum SupplyClosetFrames {
	NONE = 0,
	BONNIE
}

enum EastHallFrames {
	NONE = 0,
	CHICA_1,
	CHICA_2,
	FREDDY,
	NONE_CREEPY_1,
	NONE_CREEPY_2
}

enum EastHallCornerFrames {
	NONE = 0,
	CHICA_1,
	CHICA_2,
	CHICA_3,
	FREDDY,
	NONE_NEWS_1,
	NONE_NEWS_2,
	NONE_NEWS_3,
	NONE_NEWS_4
}

enum BackstageFrames {
	NONE = 0,
	NONE_CREEPY,
	BONNIE,
	BONNIE_CREEPY
}

enum RestroomsFrames {
	NONE = 0,
	CHICA_1,
	CHICA_2,
	FREDDY
}

@onready var feed_sprite: AnimatedSprite2D = $FeedSprite
@onready var foxy_run_anim: AnimatedSprite2D = $FoxyRunAnim
@onready var camera: Camera2D = $Camera
@onready var camera_pan_interval: Timer = $CameraPanInterval
@onready var static_sprite: AnimatedSprite2D = $Camera/Static
@onready var blip_flash: AnimatedSprite2D = $Camera/BlipFlash
@onready var rec_light: Sprite2D = $Camera/RecLight
@onready var audio_only: Sprite2D = $Camera/AudioOnly
@onready var audio_only_blink_interval: Timer = $AudioOnlyBlinkInterval
@onready var cut_feed_timer: Timer = $CutFeedTimer
@onready var static_alpha_interval: Timer = $StaticAlphaInterval

@onready var blip_snd: AudioStreamPlayer = $Sound/Blip
@onready var cam_whir_snd: AudioStreamPlayer = $Sound/CameraWhir
@onready var cut_feed_snd: AudioStreamPlayer = $Sound/CutFeed
@onready var foxy_run_snd: AudioStreamPlayer = $Sound/FoxyRun

var cam_dir: float = -1.0
var cam_dir_last: float = 1.0

var current_feed: Global.Location = Global.Location.SHOW_STAGE

var west_hall_flicker_timer: float = 0.0
var west_hall_flicker_length: float = 0.0

var randomness: int = 0

var foxy_run_played: bool = false

var twitch_random: int = 0

signal foxy_run_finished


func _ready() -> void:
	Global.bonnie.location_changed.connect(_on_animatronic_location_changed)
	Global.chica.location_changed.connect(_on_animatronic_location_changed)
	Global.freddy.location_changed.connect(_on_animatronic_location_changed)
	Global.foxy.state_changed.connect(_on_foxy_state_changed)
	
	cam_whir_snd.volume_linear = 0.0
	cut_feed_snd.volume_linear = 0.0


func _process(delta: float) -> void:
	update_camera(delta)
	
	if current_feed == Global.Location.WEST_HALL:
		if Global.foxy.current_state == Foxy.State.LEFT:
			if not foxy_run_played:
				if not foxy_run_anim.is_playing():
					foxy_run_anim.play("default")
					foxy_run_anim.show()
					foxy_run_snd.play()
	elif foxy_run_anim.visible:
		foxy_run_anim.hide()
	
	west_hall_flicker_timer += delta
	
	if west_hall_flicker_timer >= WEST_HALL_FLICKER_INTERVAL:
		west_hall_flicker_timer -= WEST_HALL_FLICKER_INTERVAL
		
		if randi_range(1, 4) == 1:
			west_hall_flicker_length = WEST_HALL_FLICKER_INTERVAL
	
	if current_feed == Global.Location.WEST_HALL:
		if west_hall_flicker_length > 0:
			feed_sprite.frame = WestHallFrames.LIGHT_OFF
			west_hall_flicker_length -= delta
		else:
			feed_sprite.frame = get_feed_frame()
	
	elif current_feed == Global.Location.WEST_HALL_CORNER \
	and Global.bonnie.current_location == Global.Location.WEST_HALL_CORNER \
	and Global.night_number >= 4:
		if twitch_random < 25:
			feed_sprite.frame = get_feed_frame()
		elif twitch_random < 29:
			feed_sprite.frame = WestHallCornerFrames.BONNIE_2
		else:
			feed_sprite.frame = WestHallCornerFrames.BONNIE_3
	
	elif current_feed == Global.Location.WEST_HALL_CORNER \
	and Global.bonnie.current_location != Global.Location.WEST_HALL_CORNER \
	and Global.golden_freddy_primed \
	and not Global.golden_freddy_seen:
		feed_sprite.frame = WestHallCornerFrames.NONE_GOLDEN_FREDDY
		Global.golden_freddy_seen = true
		$Sound/GoldenFreddyLaugh.play()
	
	elif current_feed == Global.Location.EAST_HALL_CORNER \
	and Global.chica.current_location == Global.Location.EAST_HALL_CORNER \
	and Global.night_number >= 4:
		if twitch_random < 25:
			feed_sprite.frame = get_feed_frame()
		elif twitch_random < 29:
			feed_sprite.frame = EastHallCornerFrames.CHICA_2
		else:
			feed_sprite.frame = EastHallCornerFrames.CHICA_3


func change_camera(location: Global.Location) -> void:
	current_feed = location


## Sets camera feed animation and frame to match selected feed and game state
func update_feed() -> void:
	# If the feed was just cut, wait for the static to end before updating
	if not cut_feed_timer.is_stopped():
		await cut_feed_timer.timeout
	
	# If we're not in the kitchen, make the feed sprite visible, hide the
	# audio only message, and set the animation and frame.
	if current_feed != Global.Location.KITCHEN:
		feed_sprite.show()
		audio_only.hide()
		audio_only_blink_interval.stop()
		
		feed_sprite.animation = CAM_FEED_ANIMS[current_feed]
		feed_sprite.frame = get_feed_frame()
	# Otherwise, hide the feed sprite and show the audio only message.
	else:
		feed_sprite.hide()
		audio_only.show()
		audio_only_blink_interval.start()
	
	# If the feed is updated and Freddy is in the current room, stun him
	if visible \
	and current_feed == Global.freddy.current_location \
	and Global.freddy.current_location != Global.Location.EAST_HALL_CORNER \
	and Global.freddy.ai_level < 10:
		Global.freddy.camera_stall_time = \
		Freddy.STALL_TIMES[Global.freddy.ai_level]


## Returns the correct animation frame index for
## the current state of the watched room.
func get_feed_frame() -> int:
	var bonnie_loc: Global.Location = Global.bonnie.current_location
	var chica_loc: Global.Location = Global.chica.current_location
	var freddy_loc: Global.Location = Global.freddy.current_location
	
	match current_feed:
		Global.Location.SHOW_STAGE:
			if bonnie_loc == Global.Location.SHOW_STAGE \
			and chica_loc == Global.Location.SHOW_STAGE:   
				return ShowStageFrames.ALL
			elif chica_loc == Global.Location.SHOW_STAGE:
				return ShowStageFrames.FREDDY_AND_CHICA
			elif bonnie_loc == Global.Location.SHOW_STAGE:
				return ShowStageFrames.FREDDY_AND_BONNIE
			elif freddy_loc == Global.Location.SHOW_STAGE:
				if randomness <= 10:
					return ShowStageFrames.FREDDY_LOOKING
				else:
					return ShowStageFrames.FREDDY_ONLY
			else:
				return ShowStageFrames.NONE
		
		Global.Location.DINING_AREA:
			if bonnie_loc == Global.Location.DINING_AREA:
				return DiningAreaFrames.BONNIE_1
			elif chica_loc == Global.Location.DINING_AREA:
				return DiningAreaFrames.CHICA_1
			elif freddy_loc == Global.Location.DINING_AREA:
				return DiningAreaFrames.FREDDY
			else:
				return DiningAreaFrames.NONE
		
		Global.Location.PIRATE_COVE:
			match Global.foxy.current_state:
				Foxy.State.HIDING:
					return PirateCoveFrames.STATE_HIDING
				Foxy.State.PEEKING:
					return PirateCoveFrames.STATE_PEEKING
				Foxy.State.READY:
					return PirateCoveFrames.STATE_READY
				Foxy.State.LEFT:
					if randomness <= 10:
						return PirateCoveFrames.STATE_LEFT_ITSME
					else:
						return PirateCoveFrames.STATE_LEFT
		
		Global.Location.WEST_HALL:
			if bonnie_loc == Global.Location.WEST_HALL:
				return WestHallFrames.LIGHT_ON_BONNIE
			else:
				return WestHallFrames.LIGHT_ON_NONE
		
		Global.Location.WEST_HALL_CORNER:
			if bonnie_loc == Global.Location.WEST_HALL_CORNER:
				return WestHallCornerFrames.BONNIE_1
			else:
				if randomness < 2:
					return WestHallCornerFrames.NONE_CREEPY
				else:
					return WestHallCornerFrames.NONE
		
		Global.Location.SUPPLY_CLOSET:
			if bonnie_loc == Global.Location.SUPPLY_CLOSET:
				return SupplyClosetFrames.BONNIE
			else:
				return SupplyClosetFrames.NONE
		
		Global.Location.EAST_HALL:
			if chica_loc == Global.Location.EAST_HALL:
				return EastHallFrames.CHICA_1
			elif freddy_loc == Global.Location.EAST_HALL:
				return EastHallFrames.FREDDY
			else:
				if randomness == 99:
					return EastHallFrames.NONE_CREEPY_1
				elif randomness == 100:
					return EastHallFrames.NONE_CREEPY_2
				else:
					return EastHallFrames.NONE
		
		Global.Location.EAST_HALL_CORNER:
			if chica_loc == Global.Location.EAST_HALL_CORNER:
				return EastHallCornerFrames.CHICA_1
			elif freddy_loc == Global.Location.EAST_HALL_CORNER:
				return EastHallCornerFrames.FREDDY
			else:
				if randomness == 97:
					return EastHallCornerFrames.NONE_NEWS_1
				elif randomness == 98:
					return EastHallCornerFrames.NONE_NEWS_2
				elif randomness == 99:
					return EastHallCornerFrames.NONE_NEWS_3
				elif randomness == 100:
					return EastHallCornerFrames.NONE_NEWS_4
				else:
					return EastHallCornerFrames.NONE
		
		Global.Location.BACKSTAGE:
			if bonnie_loc == Global.Location.BACKSTAGE:
				if randomness <= 10:
					return BackstageFrames.BONNIE_CREEPY
				else:
					return BackstageFrames.BONNIE
			elif randomness <= 5:
				return BackstageFrames.NONE_CREEPY
			else:
				return BackstageFrames.NONE
		
		Global.Location.RESTROOMS:
			if chica_loc == Global.Location.RESTROOMS:
				return RestroomsFrames.CHICA_1
			elif freddy_loc == Global.Location.RESTROOMS:
				return RestroomsFrames.FREDDY
			else:
				return RestroomsFrames.NONE
	
	return 0


## Camera's automatic panning logic.
func update_camera(delta: float) -> void:
	if cam_dir == 0.0:
		return
	
	camera.position.x += CAM_SPEED * cam_dir * delta
	
	if camera.position.x <= -160.0:
		cam_dir_last = cam_dir
		cam_dir = 0.0
		camera.position.x = -160.0
		camera_pan_interval.start()
	elif camera.position.x >= 160.0:
		cam_dir_last = cam_dir
		cam_dir = 0.0
		camera.position.x = 160.0
		camera_pan_interval.start()


## Called when an animatronic moves to or from the room you're watching.
## Hides the feed sprite and does some glitch effects.
func cut_feed() -> void:
	if not visible:
		return
	
	feed_sprite.hide()
	static_alpha_interval.stop()
	static_sprite.self_modulate.a8 = 255
	cut_feed_snd.stream = cut_feed_sounds.pick_random()
	cut_feed_snd.play()
	cut_feed_timer.start()
	blip_flash.show()
	blip_flash.play()


func _on_camera_pan_interval_timeout() -> void:
	cam_dir = cam_dir_last * -1.0


func _on_camera_view_ui_map_button_pressed(
	camera_location: Global.Location) -> void:
	current_feed = camera_location
	update_feed()
	
	blip_flash.show()
	blip_flash.play()
	blip_snd.play()


func _on_animatronic_location_changed(
	new_location: Global.Location,
	old_location: Global.Location) -> void:
	if (current_feed == new_location or current_feed == old_location) \
	and visible:
		cut_feed()
	
	update_feed()


func _on_foxy_state_changed(_state: Foxy.State):
	if current_feed == Global.Location.PIRATE_COVE:	# this shouldn't ever happen
		cut_feed()
	
	update_feed()


func _on_blip_flash_animation_finished() -> void:
	blip_flash.hide()


func _on_rec_light_blink_interval_timeout() -> void:
	rec_light.visible = not rec_light.visible


func _on_audio_only_blink_interval_timeout() -> void:
	audio_only.visible = not audio_only.visible


func _on_static_alpha_interval_timeout() -> void:
	static_sprite.self_modulate.a8 = randi_range(100, 200)


func _on_cut_feed_timer_timeout() -> void:
	if current_feed != Global.Location.KITCHEN:
		static_sprite.show()
	
	static_sprite.self_modulate.a8 = 127
	static_alpha_interval.start()
	cut_feed_snd.stop()


func _on_visibility_changed() -> void:
	if visible:
		randomness = randi_range(1, 100)
		update_feed()
		cam_whir_snd.volume_linear = 1.0
		cut_feed_snd.volume_linear = 1.0
		
		blip_flash.show()
		blip_flash.play()
		blip_snd.play()
	else:
		if cam_whir_snd != null: cam_whir_snd.volume_linear = 0.0
		if cut_feed_snd != null: cut_feed_snd.volume_linear = 0.0


func _on_feed_sprite_animation_finished() -> void:
	pass


func _on_foxy_run_anim_animation_finished() -> void:
	foxy_run_anim.hide()
	foxy_run_played = true
	foxy_run_finished.emit()


func _on_twitch_interval_timeout() -> void:
	twitch_random = randi_range(1, 30)
