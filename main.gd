extends Node

@export var title_scene: PackedScene
@export var game_scene: PackedScene
@export var new_game_intro_scene: PackedScene
@export var night_intro_scene: PackedScene
@export var night_outro_scene: PackedScene
@export var game_over_scene: PackedScene
@export var custom_night_setup_scene: PackedScene

@onready var save_data: Node = $SaveData

@onready var viewport_texture: TextureRect = $ViewportTexture

var active_scene: Node = null


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_data.load_game()
	init_title_scene()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Toggle Fullscreen"):
		var window := get_window()
		
		if window.mode == Window.MODE_FULLSCREEN:
			window.mode = Window.MODE_WINDOWED
		else:
			window.mode = Window.MODE_FULLSCREEN


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_data.save_game()
		get_tree().quit()


func capture_screen() -> void:
	var viewport: Viewport = get_viewport()
	var viewport_image: Image = viewport.get_texture().get_image()
	
	var viewport_rect := viewport.get_visible_rect()
	viewport_image.resize(int(viewport_rect.size.x), int(viewport_rect.size.y))
	
	viewport_texture.texture = ImageTexture.create_from_image(viewport_image)


func init_title_scene() -> void:
	if active_scene != null:
		active_scene.queue_free()
	
	active_scene = title_scene.instantiate()
	active_scene.new_game_pressed.connect(_on_title_new_game_pressed)
	active_scene.continue_pressed.connect(_on_title_continue_pressed)
	active_scene.night_six_pressed.connect(_on_title_night_six_pressed)
	active_scene.custom_night_pressed.connect(_on_title_custom_night_pressed)
	add_child(active_scene)


func init_new_game_intro_scene() -> void:
	capture_screen()
	viewport_texture.show()
	
	var new_scene := new_game_intro_scene.instantiate()
	
	active_scene.get_sound().reparent(new_scene)
	
	new_scene.faded_in.connect(_on_new_game_intro_faded_in)
	new_scene.finished.connect(_on_new_game_intro_finished)
	
	if active_scene != null:
		active_scene.queue_free()
	
	active_scene = new_scene
	add_child(active_scene)

func init_night_intro_scene() -> void:
	if active_scene != null:
		active_scene.queue_free()
	
	active_scene = night_intro_scene.instantiate()
	active_scene.finished.connect(_on_night_intro_finished)
	add_child(active_scene)


func init_game_scene() -> void:
	if active_scene != null:
		active_scene.queue_free()
	
	active_scene = game_scene.instantiate()
	active_scene.night_completed.connect(_on_game_night_completed)
	active_scene.game_over.connect(_on_game_over)
	add_child(active_scene)


func init_night_outro_scene() -> void:
	save_data.save_game()
	
	capture_screen()
	viewport_texture.show()
	
	var new_scene: Node = night_outro_scene.instantiate()
	
	new_scene.faded_in.connect(_on_night_outro_faded_in)
	new_scene.finished.connect(_on_night_outro_finished)
	
	if active_scene != null:
		active_scene.queue_free()
	
	active_scene = new_scene
	add_child(active_scene)


func init_game_over_scene() -> void:
	if active_scene != null:
		active_scene.queue_free()
	
	active_scene = game_over_scene.instantiate()
	active_scene.finished.connect(_on_game_over_scene_finished)
	add_child(active_scene)
	
	save_data.save_game()


func init_custom_night_setup_scene() -> void:
	capture_screen()
	viewport_texture.show()
	
	var new_scene: Node = custom_night_setup_scene.instantiate()
	
	active_scene.get_sound().reparent(new_scene)
	
	new_scene.faded_in.connect(_on_custom_night_setup_faded_in)
	new_scene.start_game.connect(_on_custom_night_setup_start_game)
	new_scene.return_to_title.connect(_on_custom_night_setup_return_to_title)
	
	if active_scene != null:
		active_scene.queue_free()
	
	active_scene = new_scene
	add_child(active_scene)


func _on_title_new_game_pressed() -> void:
	Global.night_number = 1
	init_new_game_intro_scene()


func _on_title_continue_pressed() -> void:
	Global.night_number = mini(Global.night_number, 5)
	init_night_intro_scene()


func _on_title_night_six_pressed() -> void:
	Global.night_number = 6
	init_night_intro_scene()


func _on_title_custom_night_pressed() -> void:
	init_custom_night_setup_scene()


func _on_new_game_intro_faded_in() -> void:
	viewport_texture.hide()


func _on_new_game_intro_finished() -> void:
	init_night_intro_scene()


func _on_night_intro_finished() -> void:
	init_game_scene()


func _on_game_night_completed() -> void:
	if Global.night_number > Global.highest_night:
		Global.highest_night = Global.night_number
	
	if Global.night_number < 7:
		Global.night_number += 1
	
	init_night_outro_scene()


func _on_night_outro_faded_in() -> void:
	viewport_texture.hide()


func _on_night_outro_finished() -> void:
	if Global.night_number <= 5:
		init_night_intro_scene()
	else:
		Global.night_number = 5
		init_title_scene()


func _on_game_over() -> void:
	init_game_over_scene()


func _on_game_over_scene_finished() -> void:
	init_title_scene()


func _on_custom_night_setup_faded_in() -> void:
	viewport_texture.hide()


func _on_custom_night_setup_start_game() -> void:
	Global.night_number = 7
	init_night_intro_scene()


func _on_custom_night_setup_return_to_title() -> void:
	init_title_scene()
