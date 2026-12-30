extends Node

const FAN_VOLUME_OFFSET: float = 10.0
const HALLUCINATION_LENGTH: float = 0.016666666667 * 100.0	# 100 frames at 60 FPS

@export var phone_calls: Array[AudioStreamWAV]
@export var breath_sounds: Array[AudioStreamWAV]
@export var kitchen_sounds: Array[AudioStreamWAV]
@export var freddy_laughs: Array[AudioStreamWAV]

@onready var office: Office = $Office
@onready var office_camera: Camera2D = $Office/Camera
@onready var camera_view: CameraView = $CameraView
@onready var camera_view_camera: Camera2D = $CameraView/Camera
@onready var camera_view_ui: Control = $CanvasLayer/CameraViewUI
@onready var monitor_flip_anim: AnimatedSprite2D = $CanvasLayer/MonitorFlipAnim
@onready var extra_power_drain_interval: Timer = $ExtraPowerDrainInterval
@onready var game_hud: GameHUD = $CanvasLayer/GameHUD
@onready var bonnie_jumpscare: AnimatedSprite2D = $CanvasLayer/BonnieJumpscare/Sprite
@onready var bonnie_jumpscare_shader: Control = $CanvasLayer/BonnieJumpscare/PerspectiveShader
@onready var chica_jumpscare: AnimatedSprite2D = $CanvasLayer/ChicaJumpscare/Sprite
@onready var chica_jumpscare_shader: Control = $CanvasLayer/BonnieJumpscare/PerspectiveShader
@onready var foxy_jumpscare: AnimatedSprite2D = $FoxyJumpscare/Sprite
@onready var foxy_jumpscare_shader: Control = $CanvasLayer/BonnieJumpscare/PerspectiveShader
@onready var freddy_jumpscare: AnimatedSprite2D = $FreddyJumpscare/Sprite
@onready var freddy_jumpscare_shader: Control = $CanvasLayer/BonnieJumpscare/PerspectiveShader
@onready var freddy_power_out_jumpscare: AnimatedSprite2D = $CanvasLayer/FreddyPowerOutJumpscare/Sprite
@onready var jumpscare_delay: Timer = $JumpscareDelay
@onready var jumpscare_length: Timer = $JumpscareLength
@onready var breath_sound_interval: Timer = $BreathSoundInterval
@onready var kitchen_sound_interval: Timer = $KitchenSoundInterval
@onready var foxy_death_timer: Timer = $FoxyDeathTimer
@onready var foxy_arrival_delay: Timer = $FoxyArrivalDelay
@onready var freddy_jumpscare_interval: Timer = $FreddyJumpscareInterval
@onready var freddy_power_out_appear_timer: Timer = $FreddyPowerOutAppearTimer
@onready var freddy_power_out_musicbox_timer: Timer = $FreddyPowerOutMusicBoxTimer
@onready var freddy_power_out_jumpscare_interval: Timer = $FreddyPowerOutJumpscareInterval
@onready var hallucination: AnimatedSprite2D = $CanvasLayer/Hallucination

@onready var cold_presence_snd: AudioStreamPlayer = $Sound/ColdPresence
@onready var fan_snd: AudioStreamPlayer = $Sound/Fan
@onready var monitor_flip_up_snd: AudioStreamPlayer = $Sound/MonitorFlipUp
@onready var monitor_flip_down_snd: AudioStreamPlayer = $Sound/MonitorFlipDown
@onready var jumpscare_snd: AudioStreamPlayer = $Sound/Jumpscare
@onready var phone_call_snd: AudioStreamPlayer = $Sound/PhoneCall
@onready var breath_snd: AudioStreamPlayer = $Sound/Breath
@onready var power_down_snd: AudioStreamPlayer = $Sound/PowerDown
@onready var power_out_ambience_snd: AudioStreamPlayer = $Sound/PowerOutAmbience
@onready var danger_ambience_snd: AudioStreamPlayer = $Sound/DangerAmbience
@onready var hallucination_snd: AudioStreamPlayer = $Sound/Hallucination
@onready var freddy_whisper_snd: AudioStreamPlayer = $Sound/FreddyWhisper
@onready var knocking_snd: AudioStreamPlayer = $Sound/Knocking
@onready var bonnie_voice_snd: AudioStreamPlayer2D = $Sound/BonnieVoice
@onready var chica_voice_snd: AudioStreamPlayer2D = $Sound/ChicaVoice
@onready var organ_snd: AudioStreamPlayer2D = $Sound/Organ
@onready var bonnie_footsteps_snd: AudioStreamPlayer2D = $Sound/BonnieFootsteps
@onready var chica_footsteps_snd: AudioStreamPlayer2D = $Sound/ChicaFootsteps
@onready var kitchen_snd: AudioStreamPlayer2D = $Sound/Kitchen
@onready var pirate_song_snd: AudioStreamPlayer2D = $Sound/PirateSong
@onready var foxy_knock_snd: AudioStreamPlayer2D = $Sound/FoxyKnock
@onready var freddy_laugh_snd: AudioStreamPlayer2D = $Sound/FreddyLaugh
@onready var freddy_music_box_snd: AudioStreamPlayer2D = $Sound/FreddyMusicBox
@onready var freddy_footsteps_snd: AudioStreamPlayer2D = $Sound/FreddyFootsteps

var camera_view_active: bool = false
var power_usage: int = 1
var hour_counter: int = 0  # 0 = 12 AM
var seconds_counter: int = 0

var foxy_stopped_count: int = 0

var power_down: bool = false
var freddy_power_out_appear_count: int = 0
var freddy_power_out_musicbox_count: int = 0

var hallucination_active: bool = false
var hallucination_random: int = 0
var hallucination_counter: float = 0

signal night_completed
signal game_over
signal scott_is_finished
signal power_ran_out
signal freddy_power_out_appear
signal freddy_power_out_musicbox_done
signal golden_freddy_got_you

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	init_game()


func _process(delta: float) -> void:
	# HUD updates
	update_power_usage()
	game_hud.update_usage_meter(power_usage)
	game_hud.update_power_left_counter()
	game_hud.update_time_display(hour_counter)
	
	if Global.power_left <= 0 and not power_down:	# Begin blackout sequence
		power_down = true
		power_ran_out.emit()
	
	update_location_sounds()
	
	update_danger_ambience()
	
	update_stall_timers(delta)
	
	update_controller_guides_visibility()
	
	update_dev_cheat_input()


func _physics_process(delta: float) -> void:
	# Hallucination state updates per frame in the original game (60hz),
	# so I put it here.
	update_hallucination_vars(delta)


## Sets game variables to their initial state.
func init_game() -> void:
	Global.bonnie.location_changed.connect(_on_bonnie_location_changed)
	Global.chica.location_changed.connect(_on_chica_location_changed)
	Global.freddy.location_changed.connect(_on_freddy_location_changed)
	Global.foxy.state_changed.connect(_on_foxy_state_changed)
	
	update_glyphs()
	Global.input_device_changed.connect(_on_input_device_changed)

	# Set animatronic's AI levels depending on the current night, unless it's
	# night 7, in which case the player has already set the AI levels
	if Global.night_number < 7:
		Global.bonnie.ai_level = Bonnie.AI_LEVELS[Global.night_number - 1]
		Global.chica.ai_level = Chica.AI_LEVELS[Global.night_number - 1]
		Global.foxy.ai_level = Foxy.AI_LEVELS[Global.night_number - 1]
		Global.freddy.ai_level = Freddy.AI_LEVELS[Global.night_number - 1]
		
		# On Night 3, Freddy's AI level is a coin toss between 1 and 2
		if Global.night_number == 3:
			Global.freddy.ai_level += randi_range(0, 1)
	
	# Reset animatronic locations/state for Foxy
	# These are static, global variables so they need to be manually reset,
	# compared to the variables in this script.
	Global.bonnie.current_location = Global.Location.SHOW_STAGE
	Global.chica.current_location = Global.Location.SHOW_STAGE
	Global.freddy.current_location = Global.Location.SHOW_STAGE
	Global.foxy.current_state = Foxy.State.HIDING
	
	Global.golden_freddy_primed = false
	Global.golden_freddy_seen = false
	Global.golden_freddy_appeared = false
	
	# Reset Freddy + Foxy camera stall time
	Global.freddy.camera_stall_time = 0.0
	Global.foxy.camera_stall_time = 0.0
	
	# Reset power left counter
	Global.power_left = 999
	
	# Play phone call for Night 1-5, skip for 6 and 7, they don't have a call
	if Global.night_number <= 5:
		phone_call_snd.stream = phone_calls[Global.night_number - 1]
		phone_call_snd.play()
	else:
		scott_is_finished.emit()
	
	# Set up extra power drain for Nights 2 and up
	match Global.night_number:
		1:
			pass
		2:
			extra_power_drain_interval.wait_time = 6.0
			extra_power_drain_interval.start()
		3:
			extra_power_drain_interval.wait_time = 5.0
			extra_power_drain_interval.start()
		4:
			extra_power_drain_interval.wait_time = 4.0
			extra_power_drain_interval.start()
		_:
			extra_power_drain_interval.wait_time = 3.0
			extra_power_drain_interval.start()
	
	# These sounds are constantly playing on a loop, but have their volume set
	# to 0 when their conditions are inactive.
	
	danger_ambience_snd.volume_linear = 0.0
	danger_ambience_snd.play()
	
	hallucination_snd.volume_linear = 0.0
	hallucination_snd.play()
	
	bonnie_voice_snd.volume_linear = 0.0
	bonnie_voice_snd.play()
	
	chica_voice_snd.volume_linear = 0.0
	chica_voice_snd.play()


## Sets textures of controller guides to match currently used gamepad.
func update_glyphs() -> void:
	match Global.current_input_device:
		# Playstation gamepad
		Global.InputDevice.PAD_DUALSHOCK:
			var glyphs := Global.DS4_GLYPHS
			
			$Office/ControllerGlyphs/LeftDoor.texture = glyphs["l1"]
			$Office/ControllerGlyphs/LeftLight.texture = glyphs["l2"]
			$Office/ControllerGlyphs/RightDoor.texture = glyphs["r1"]
			$Office/ControllerGlyphs/RightLight.texture = glyphs["r2"]
		
		# All other gamepads use Xbox glyphs for now
		_:
			var glyphs := Global.XBOX_GLYPHS
			
			$Office/ControllerGlyphs/LeftDoor.texture = glyphs["lb"]
			$Office/ControllerGlyphs/LeftLight.texture = glyphs["lt"]
			$Office/ControllerGlyphs/RightDoor.texture = glyphs["rb"]
			$Office/ControllerGlyphs/RightLight.texture = glyphs["rt"]


## Synchronizes power_usage with current game state.
func update_power_usage() -> void:
	power_usage = 1
	if office.left_door_active:
		power_usage += 1
	if office.right_door_active:
		power_usage += 1
	if office.light_active != Office.LightActive.NONE:
		power_usage += 1
	if camera_view.visible:
		power_usage += 1


## Set volume of room specific sounds based on camera view location.
func update_location_sounds() -> void:
	# Looking at the kitchen on cams makes Chica and Freddy's kitchen sounds
	# louder
	if camera_view_active and camera_view.current_feed == Global.Location.KITCHEN:
		kitchen_snd.volume_linear = 1.0
		kitchen_snd.panning_strength = 0.0
		freddy_music_box_snd.volume_linear = 1.0
		freddy_music_box_snd.panning_strength = 0.0
	else:
		# Looking at Pirate Cove make Foxy's pirate song louder
		if camera_view_active and camera_view.current_feed == Global.Location.PIRATE_COVE:
			pirate_song_snd.volume_linear = 1.0
			pirate_song_snd.panning_strength = 0.0
		else:
			pirate_song_snd.volume_linear = 0.15
			pirate_song_snd.panning_strength = 2.0
		
		kitchen_snd.volume_linear = 0.2
		kitchen_snd.panning_strength = 2.0
		freddy_music_box_snd.volume_linear = 0.2
		freddy_music_box_snd.panning_strength = 2.0


## Set danger ambience volume based on animatronic locations.
func update_danger_ambience() -> void:
	# True when Bonnie is in West Hall or closer
	var bonnie_danger: bool = Global.bonnie.current_location in [
		Global.Location.WEST_HALL,
		Global.Location.WEST_HALL_CORNER,
		Global.Location.SUPPLY_CLOSET,
		Global.Location.LEFT_DOOR,
		Global.Location.OFFICE
	]
	# True when Chica is in East Hall or closer
	var chica_danger: bool = Global.chica.current_location in [
		Global.Location.EAST_HALL,
		Global.Location.EAST_HALL_CORNER,
		Global.Location.KITCHEN,
		Global.Location.RIGHT_DOOR,
		Global.Location.OFFICE
	]
	# True when Foxy is peeking, ready to run, or on his way
	var foxy_danger: bool = Global.foxy.current_state >= Foxy.State.PEEKING
	
	if office.freddy_inside:
		danger_ambience_snd.volume_linear = 1.0			# Danger ambience plays at max volume when Freddy is in the office
	elif foxy_danger:
		if bonnie_danger and chica_danger:
			danger_ambience_snd.volume_linear = 0.75	# All 3 danger conditions
		elif bonnie_danger or chica_danger:
			danger_ambience_snd.volume_linear = 0.5		# 2 danger conditions
		else:
			danger_ambience_snd.volume_linear = 0.3		# 1 danger condition
	elif bonnie_danger or chica_danger:
		danger_ambience_snd.volume_linear = 0.3			# 1-2 danger conditions
	else:
		danger_ambience_snd.volume_linear = 0.0			# 0 danger conditions


## Checks dev cheat inputs and handles relevant behavior.
func update_dev_cheat_input() -> void:
	if Input.is_action_pressed("Dev Cheat Activate 1"):
		if Input.is_action_pressed("Dev Cheat Activate 2"):
			if Input.is_action_just_pressed("Dev Cheat Skip Night"):
				night_completed.emit()
			
			elif Input.is_action_just_pressed("Dev Cheat Power Out"):
				Global.power_left = 0
			
			elif Input.is_action_just_pressed("Dev Cheat Bonnie Jumpscare"):
				_on_jumpscare_delay_timeout(bonnie_jumpscare)
				bonnie_jumpscare.show()
				bonnie_jumpscare_shader.show()
			
			elif Input.is_action_just_pressed("Dev Cheat Chica Jumpscare"):
				_on_jumpscare_delay_timeout(chica_jumpscare)
				chica_jumpscare.show()
				chica_jumpscare_shader.show()
			
			elif Input.is_action_just_pressed("Dev Cheat Foxy Jumpscare"):
				_on_jumpscare_delay_timeout(foxy_jumpscare)
				foxy_jumpscare.show()
				foxy_jumpscare_shader.show()
			
			elif Input.is_action_just_pressed("Dev Cheat Freddy Jumpscare"):
				_on_jumpscare_delay_timeout(freddy_jumpscare)
				freddy_jumpscare.show()
				freddy_jumpscare_shader.show()
			
			elif Input.is_action_just_pressed("Dev Cheat Freddy Power Out Jumpscare"):
				freddy_power_out_jumpscare.show()
				_on_jumpscare_delay_timeout(freddy_power_out_jumpscare)


## Decrement Foxy and Freddy's camera stall timers.
func update_stall_timers(delta: float) -> void:
	if Global.foxy.camera_stall_time > 0.0:
		Global.foxy.camera_stall_time -= delta
	
	if Global.freddy.camera_stall_time > 0.0:
		Global.freddy.camera_stall_time -= delta


## Set controller guide visibility based on current input device.
func update_controller_guides_visibility() -> void:
	if Global.show_controller_guides \
	and Global.current_input_device != Global.InputDevice.KBM:
		if not $Office/ControllerGlyphs.visible:
			$Office/ControllerGlyphs.show()
	else:
		if $Office/ControllerGlyphs.visible:
			$Office/ControllerGlyphs.hide()


## Update variables related to hallucination event.
func update_hallucination_vars(delta: float) -> void:
	hallucination_random = randi_range(0, 9)
	
	if hallucination_active:
		hallucination_snd.volume_linear = 1.0
		
		hallucination_counter += delta

		if hallucination_counter >= HALLUCINATION_LENGTH:
			hallucination_active = false
			hallucination_counter = 0.0
			hallucination.hide()
			return
		
		if hallucination_random == 1:
			hallucination.show()
		else:
			hallucination.hide()
	else:
		hallucination.hide()
		hallucination_snd.volume_linear = 0.0


## Change game state from "office mode" to "camera view mode".
func show_camera_view() -> void:
	office_camera.enabled = false
	camera_view_camera.enabled = true
	camera_view.show()
	camera_view_ui.show()
	if Global.current_input_device != Global.InputDevice.KBM:
		camera_view_ui.get_location_button(camera_view.current_feed).grab_focus()
	
	office.hide()


## Change game state from "camera view mode" to "office mode".
func hide_camera_view() -> void:
	camera_view_camera.enabled = false
	office_camera.enabled = true
	office.show()
	camera_view.hide()
	camera_view_ui.hide()
	
	Global.foxy.camera_stall_time = randf_range(0.83, 17.48)	# frame counts in original game


## Play animation for flipping monitor up, update related jumpscare variables
func monitor_flip_up() -> void:
	monitor_flip_anim.show()
	monitor_flip_anim.play("default")
	monitor_flip_down_snd.stop()
	monitor_flip_up_snd.play()
	
	if office.freddy_inside:
		freddy_jumpscare_interval.stop()


## Play animation for flipping monitor down, update related jumpscare variables
func monitor_flip_down() -> void:
	monitor_flip_anim.show()
	monitor_flip_anim.play("default", -1.0, true)
	monitor_flip_up_snd.stop()
	monitor_flip_down_snd.play()
	
	if office.bonnie_inside:
		bonnie_jumpscare.frame = 0
		bonnie_jumpscare.show()
		bonnie_jumpscare_shader.show()
		jumpscare_delay.start()
		jumpscare_delay.timeout.connect(_on_jumpscare_delay_timeout.bind(bonnie_jumpscare))
	elif office.chica_inside:
		chica_jumpscare.frame = 0
		chica_jumpscare.show()
		chica_jumpscare_shader.show()
		jumpscare_delay.start()
		jumpscare_delay.timeout.connect(_on_jumpscare_delay_timeout.bind(chica_jumpscare))
	elif office.freddy_inside:
		freddy_jumpscare_interval.start()


func _on_game_hud_flip_camera() -> void:
	camera_view_active = not camera_view_active
	
	if camera_view_active:
		monitor_flip_up()
	else:
		hide_camera_view()
		monitor_flip_down()


func _on_monitor_flip_anim_animation_finished() -> void:
	if camera_view_active:
		show_camera_view()
	
	monitor_flip_anim.hide()


func _on_play_organ_interval_timeout() -> void:
	if randi_range(1, 30) == 1:
		if not organ_snd.playing:
			organ_snd.play()


func _on_bonnie_movement_interval_timeout() -> void:
	if Global.bonnie.movement_check():
		if Global.bonnie.current_location == Global.Location.OFFICE:
			return
		
		if Global.bonnie.current_location == Global.Location.LEFT_DOOR:
			if not office.left_door_active:
				Global.bonnie.change_location(Global.Location.OFFICE)
			else:
				Global.bonnie.change_location(Global.Location.DINING_AREA)
		else:
			Global.bonnie.attempt_movement()


func _on_chica_movement_interval_timeout() -> void:
	if Global.chica.movement_check():
		if Global.chica.current_location == Global.Location.OFFICE:
			return
		
		if Global.chica.current_location == Global.Location.RIGHT_DOOR:
			if not office.right_door_active:
				Global.chica.change_location(Global.Location.OFFICE)
			else:
				Global.chica.change_location(Global.Location.EAST_HALL)
		else:
			Global.chica.attempt_movement()


func _on_foxy_movement_interval_timeout() -> void:
	if Global.foxy.current_state == Foxy.State.LEFT:
		return
	
	if camera_view_active:
		return
	
	if Global.foxy.movement_check():
		Global.foxy.attempt_movement()


func _on_freddy_movement_interval_timeout() -> void:
	# stalled by looking at him on camera
	if Global.freddy.camera_stall_time > 0:
		return
	
	# Bonnie and Chica remain on stage, cannot move
	#
	# There's no real gameplay reason, there's just
	# no visual for Freddy being absent while the
	# others remain on stage
	if Global.bonnie.current_location == Global.Location.SHOW_STAGE \
	or Global.chica.current_location == Global.Location.SHOW_STAGE:
		return
	
	# Freddy got in, no point in checking movement
	if Global.freddy.current_location == Global.Location.OFFICE:
		return
	
	# Failed movement opportunity
	if not Global.freddy.movement_check():
		return
	
	# Hasn't yet made it to outside right door
	if Global.freddy.current_location != Global.Location.EAST_HALL_CORNER:
		Global.freddy.attempt_movement()
		return
	
	# Outside right door, player is watching 4B
	if camera_view.current_feed == Global.Location.EAST_HALL_CORNER:
		return
	
	# Player blocks movement into office
	if office.right_door_active:
		Global.freddy.change_location(Global.Location.EAST_HALL)
	# Player lets Freddy in
	else:
		Global.freddy.change_location(Global.Location.OFFICE)


func _on_bonnie_location_changed(new_location: Global.Location, old_location: Global.Location):
	# Don't play movement sounds for night initialization.
	if new_location == Global.Location.SHOW_STAGE:
		return
	
	match old_location:
		Global.Location.SHOW_STAGE:
			bonnie_footsteps_snd.volume_linear = 0.1
			bonnie_footsteps_snd.panning_strength = 0.0
		Global.Location.DINING_AREA:
			bonnie_footsteps_snd.volume_linear = 0.2
			bonnie_footsteps_snd.panning_strength = 0.75
		Global.Location.BACKSTAGE:
			bonnie_footsteps_snd.volume_linear = 0.4
			bonnie_footsteps_snd.panning_strength = 1.0
		Global.Location.WEST_HALL:
			bonnie_footsteps_snd.volume_linear = 0.5
			bonnie_footsteps_snd.panning_strength = 2.0
		Global.Location.SUPPLY_CLOSET:
			bonnie_footsteps_snd.volume_linear = 0.4
			bonnie_footsteps_snd.panning_strength = 2.0
		Global.Location.WEST_HALL_CORNER:
			bonnie_footsteps_snd.volume_linear = 0.6
			bonnie_footsteps_snd.panning_strength = 2.5
		Global.Location.LEFT_DOOR:
			bonnie_footsteps_snd.volume_linear = 0.7
			bonnie_footsteps_snd.panning_strength = 2.5
	
	bonnie_footsteps_snd.play()
	
	if new_location == Global.Location.LEFT_DOOR:
		print("Bonnie moved to left door")
	elif new_location == Global.Location.OFFICE:
		print("Bonnie got in")
		breath_sound_interval.start()
	else:
		print("Bonnie moved to ", camera_view.CAM_FEED_ANIMS[new_location])


func _on_chica_location_changed(new_location: Global.Location, old_location: Global.Location) -> void:
	# Don't play movement sounds for night initialization.
	if new_location == Global.Location.SHOW_STAGE:
		return
	
	match old_location:
		Global.Location.SHOW_STAGE:
			chica_footsteps_snd.volume_linear = 0.1
			chica_footsteps_snd.panning_strength = 0.0
		Global.Location.DINING_AREA:
			chica_footsteps_snd.volume_linear = 0.2
			chica_footsteps_snd.panning_strength = 0.75
		Global.Location.RESTROOMS:
			chica_footsteps_snd.volume_linear = 0.4
			chica_footsteps_snd.panning_strength = 1.0
		Global.Location.EAST_HALL:
			chica_footsteps_snd.volume_linear = 0.5
			chica_footsteps_snd.panning_strength = 2.0
		Global.Location.KITCHEN:
			chica_footsteps_snd.volume_linear = 0.4
			chica_footsteps_snd.panning_strength = 2.0
		Global.Location.EAST_HALL_CORNER:
			chica_footsteps_snd.volume_linear = 0.6
			chica_footsteps_snd.panning_strength = 2.5
		Global.Location.RIGHT_DOOR:
			chica_footsteps_snd.volume_linear = 0.7
			chica_footsteps_snd.panning_strength = 2.5
	
	chica_footsteps_snd.play()
	
	if new_location == Global.Location.RIGHT_DOOR:
		print("Chica moved to right door")
	elif new_location == Global.Location.OFFICE:
		print("Chica got in")
		breath_sound_interval.start()
	else:
		if new_location == Global.Location.KITCHEN:
			kitchen_sound_interval.start()
		else:
			kitchen_sound_interval.stop()
		
		print("Chica moved to ", camera_view.CAM_FEED_ANIMS[new_location])


func _on_freddy_location_changed(new_location: Global.Location, old_location: Global.Location) -> void:
	# Don't play movement sounds for night initialization.
	if new_location == Global.Location.SHOW_STAGE:
		return
	
	match old_location:
		Global.Location.SHOW_STAGE:
			freddy_laugh_snd.volume_linear = 0.25
			freddy_laugh_snd.panning_strength = 0.0
			freddy_footsteps_snd.volume_linear = 0.25
			freddy_footsteps_snd.panning_strength = 0.0
		Global.Location.DINING_AREA:
			freddy_laugh_snd.volume_linear = 0.35
			freddy_laugh_snd.panning_strength = 0.75
			freddy_footsteps_snd.volume_linear = 0.35
			freddy_footsteps_snd.panning_strength = 0.75
		Global.Location.RESTROOMS:
			freddy_laugh_snd.volume_linear = 0.35
			freddy_laugh_snd.panning_strength = 1.0
			freddy_footsteps_snd.volume_linear = 0.35
			freddy_footsteps_snd.panning_strength = 1.0
		Global.Location.EAST_HALL:
			freddy_laugh_snd.volume_linear = 0.6
			freddy_laugh_snd.panning_strength = 2.0
			freddy_footsteps_snd.volume_linear = 0.6
			freddy_footsteps_snd.panning_strength = 2.0
		Global.Location.KITCHEN:
			freddy_laugh_snd.volume_linear = 0.6
			freddy_laugh_snd.panning_strength = 2.0
			freddy_footsteps_snd.volume_linear = 0.6
			freddy_footsteps_snd.panning_strength = 2.0
		Global.Location.EAST_HALL_CORNER:
			freddy_laugh_snd.volume_linear = 0.8
			freddy_laugh_snd.panning_strength = 2.5
			freddy_footsteps_snd.volume_linear = 0.8
			freddy_footsteps_snd.panning_strength = 2.5
	
	freddy_laugh_snd.stream = freddy_laughs.pick_random()
	freddy_laugh_snd.play()
	freddy_footsteps_snd.play()
	
	if new_location == Global.Location.KITCHEN:
		if not freddy_music_box_snd.playing:
			freddy_music_box_snd.play()
	else:
		freddy_music_box_snd.stop()
	
	if new_location == Global.Location.OFFICE:
		if not camera_view_active:
			freddy_jumpscare_interval.start()
		
		freddy_whisper_snd.play()
		print("Freddy got in")
	else:
		print("Freddy moved to ", camera_view.CAM_FEED_ANIMS[Global.freddy.current_location])


func _on_foxy_state_changed(state: Foxy.State) -> void:
	match state:
		Foxy.State.HIDING:
			print("Foxy is hiding")
		Foxy.State.PEEKING:
			print("Foxy is peeking")
		Foxy.State.READY:
			print("Foxy is ready to run")
		Foxy.State.LEFT:
			foxy_death_timer.start()
			print("Foxy is on his way")


func _on_camera_view_visibility_changed() -> void:
	if camera_view.visible:
		fan_snd.volume_db -= FAN_VOLUME_OFFSET
		
		if Global.golden_freddy_appeared:
			Global.golden_freddy_primed = false
			Global.golden_freddy_seen = false
			Global.golden_freddy_appeared = false
			
			$Office/GoldenFreddy.hide()
			$GoldenFreddyDeathTimer.stop()
	else:
		fan_snd.volume_db += FAN_VOLUME_OFFSET
		
		if Global.golden_freddy_seen and not Global.golden_freddy_appeared:
			$Office/GoldenFreddy.show()
			$GoldenFreddyDeathTimer.start()
			Global.golden_freddy_appeared = true
			hallucination_active = true


func _on_power_drain_interval_timeout() -> void:
	Global.power_left -= power_usage


func _on_extra_power_drain_interval_timeout() -> void:
	Global.power_left -= 1


func _on_seconds_timer_timeout() -> void:
	seconds_counter += 1
	
	if seconds_counter >= 90:
		# this looks like a bug but it's the vanilla behavior
		# the first hour is 90 seconds and every other hour is 89
		seconds_counter = 1
		hour_counter += 1
		
		if Global.night_number < 7:
			if hour_counter == 2:
				Global.bonnie.ai_level += 1
				print("Bonnie AI level increased to ", Global.bonnie.ai_level)
			elif hour_counter in [3, 4]:
				Global.bonnie.ai_level += 1
				print("Bonnie AI level increased to ", Global.bonnie.ai_level)
				Global.chica.ai_level += 1
				print("Chica AI level increased to ", Global.chica.ai_level)
				Global.foxy.ai_level += 1
				print("Foxy AI level increased to ", Global.foxy.ai_level)
		
		if hour_counter == 6:
			night_completed.emit()


func _on_jumpscare_delay_timeout(jumpscare: AnimatedSprite2D) -> void:
	jumpscare.play()
	jumpscare_snd.play()
	jumpscare_length.start()


func _on_jumpscare_length_timeout() -> void:
	game_over.emit()


func _on_breath_sound_interval_timeout() -> void:
	if not breath_snd.playing:
		breath_snd.stream = breath_sounds.pick_random()
		breath_snd.play()


func _on_kitchen_sound_interval_timeout() -> void:
	if not kitchen_snd.playing:
		kitchen_snd.stream = kitchen_sounds.pick_random()
		kitchen_snd.play()


func _on_game_hud_shut_up_scott() -> void:
	phone_call_snd.stop()
	scott_is_finished.emit()


func _on_phone_call_finished() -> void:
	scott_is_finished.emit()


func _on_foxy_death_timer_timeout() -> void:
	if office.left_door_active:
		Global.foxy.set_state([0, 1].pick_random() as Foxy.State)
		Global.power_left -= 1 + (5 * foxy_stopped_count)
		foxy_stopped_count += 1
		foxy_knock_snd.play()
		foxy_death_timer.stop()
		camera_view.foxy_run_played = false
		return
	
	if camera_view_active:
		camera_view_active = false
		hide_camera_view()
		monitor_flip_down()
	
	foxy_jumpscare.show()
	foxy_jumpscare_shader.show()
	foxy_jumpscare.frame = 0
	_on_jumpscare_delay_timeout(foxy_jumpscare)


func _on_camera_view_foxy_run_finished() -> void:
	foxy_arrival_delay.start()


func _on_foxy_arrival_delay_timeout() -> void:
	_on_foxy_death_timer_timeout()


func _on_freddy_jumpscare_interval_timeout() -> void:
	if randi_range(1, 4) == 1:
		freddy_jumpscare.show()
		freddy_jumpscare_shader.show()
		freddy_jumpscare.frame = 0
		jumpscare_delay.start()
		jumpscare_delay.timeout.connect(_on_jumpscare_delay_timeout.bind(freddy_jumpscare))


func _on_power_ran_out() -> void:
	if camera_view_active:
		camera_view_active = false
		hide_camera_view()
		monitor_flip_down()
	
	game_hud.hide()
	
	$BonnieMovementInterval.stop()
	$ChicaMovementInterval.stop()
	$FoxyMovementInterval.stop()
	$FreddyMovementInterval.stop()
	$PlayOrganInterval.stop()
	$PowerDrainInterval.stop()
	$ExtraPowerDrainInterval.stop()
	$JumpscareDelay.stop()
	$BreathSoundInterval.stop()
	$KitchenSoundInterval.stop()
	$FoxyArrivalDelay.stop()
	$FreddyJumpscareInterval.stop()
	
	cold_presence_snd.stop()
	fan_snd.stop()
	phone_call_snd.stop()
	breath_snd.stop()
	kitchen_snd.stop()
	organ_snd.stop()
	
	power_down_snd.play()
	power_out_ambience_snd.volume_linear = 0.5
	power_out_ambience_snd.play()
	
	freddy_power_out_appear_timer.start()


func _on_freddy_power_out_appear_timer_timeout() -> void:
	if randi_range(1, 5) == 1:
		freddy_power_out_appear_timer.stop()
		freddy_power_out_musicbox_timer.start()
		freddy_power_out_appear.emit()
	elif freddy_power_out_appear_count >= 4:
		freddy_power_out_appear_timer.stop()
		freddy_power_out_musicbox_timer.start()
		freddy_power_out_appear.emit()
	else:
		freddy_power_out_appear_count += 1


func _on_freddy_power_out_music_box_timer_timeout() -> void:
	if randi_range(1, 5) == 1:
		power_out_ambience_snd.stop()
		freddy_power_out_musicbox_timer.stop()
		freddy_power_out_jumpscare_interval.start()
		freddy_power_out_musicbox_done.emit()
	elif freddy_power_out_musicbox_count >= 4:
		power_out_ambience_snd.stop()
		freddy_power_out_musicbox_timer.stop()
		freddy_power_out_jumpscare_interval.start()
		freddy_power_out_musicbox_done.emit()
	else:
		freddy_power_out_musicbox_count += 1


func _on_freddy_power_out_jumpscare_interval_timeout() -> void:
	if randi_range(1, 5) == 1:
		$SecondsTimer.stop()
		freddy_power_out_jumpscare.frame = 0
		freddy_power_out_jumpscare.show()
		_on_jumpscare_delay_timeout(freddy_power_out_jumpscare)


func _on_pirate_song_interval_timeout() -> void:
	if randi_range(1, 30) == 1 \
	and Global.foxy.current_state == Foxy.State.HIDING \
	and not pirate_song_snd.playing:
		pirate_song_snd.play()


func _on_hallucination_check_interval_timeout() -> void:
	if randi_range(1, 1000) == 1:
		hallucination_active = true


func _on_bonnie_voice_interval_timeout() -> void:
	bonnie_voice_snd.volume_linear = 0.0
	bonnie_voice_snd.panning_strength = 2.0
	
	if Global.night_number < 4:
		return
	
	if Global.bonnie.current_location != Global.Location.WEST_HALL_CORNER:
		return
	
	if not camera_view_active \
	or camera_view.current_feed != Global.Location.WEST_HALL_CORNER:
		bonnie_voice_snd.volume_linear = 0.01 + (float(randi_range(0, 4)) * 0.05)
		return
	
	bonnie_voice_snd.volume_linear = 0.01 + (float(randi_range(0, 4)) * 0.2)
	bonnie_voice_snd.panning_strength = 0.0


func _on_chica_voice_interval_timeout() -> void:
	chica_voice_snd.volume_linear = 0.0
	chica_voice_snd.panning_strength = 2.0
	
	if Global.night_number < 4:
		return
	
	if Global.chica.current_location != Global.Location.EAST_HALL_CORNER:
		return
	
	if not camera_view_active \
	or camera_view.current_feed != Global.Location.EAST_HALL_CORNER:
		chica_voice_snd.volume_linear = 0.01 + (float(randi_range(0, 4)) * 0.05)
		return
	
	chica_voice_snd.volume_linear = 0.01 + (float(randi_range(0, 4)) * 0.2)
	chica_voice_snd.panning_strength = 0.0


func _on_input_device_changed() -> void:
	update_glyphs()


func _on_golden_freddy_interval_timeout() -> void:
	if randi_range(1, 34464) == 1:
		Global.golden_freddy_primed = true


func _on_golden_freddy_death_timer_timeout() -> void:
	golden_freddy_got_you.emit()


func _on_knocking_interval_timeout() -> void:
	if knocking_snd.playing:
		return
	
	if randi_range(1, 50) != 1:
		return
	
	knocking_snd.volume_linear = float(randi_range(10, 50)) * 0.01
	knocking_snd.play()
