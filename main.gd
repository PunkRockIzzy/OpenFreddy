extends Node

@export var warning_scene: PackedScene
@export var title_scene: PackedScene
@export var game_scene: PackedScene
@export var new_game_intro_scene: PackedScene
@export var night_intro_scene: PackedScene
@export var night_outro_scene: PackedScene
@export var game_over_scene: PackedScene
@export var custom_night_setup_scene: PackedScene
@export var the_end_scene: PackedScene
@export var the_end_2_scene: PackedScene
@export var the_end_3_scene: PackedScene
@export var golden_freddy_jumpscare_scene: PackedScene

@onready var viewport_texture: TextureRect = $ViewportTexture

var save_data: SaveData = null

var active_scene: Node = null


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_data = SaveData.new()
	add_child(save_data)
	save_data.load_game()
	
	init_warning_scene()


func _process(_delta: float) -> void:
	pass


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


func set_active_scene_from_packed(scene: PackedScene) -> void:
	set_active_scene_from_node(scene.instantiate())


func set_active_scene_from_node(scene: Node) -> void:
	if active_scene != null:
		active_scene.queue_free()
	
	active_scene = scene


func capture_screen() -> void:
	var viewport: Viewport = get_viewport()
	var viewport_image: Image = viewport.get_texture().get_image()
	
	var viewport_rect := viewport.get_visible_rect()
	viewport_image.resize(int(viewport_rect.size.x), int(viewport_rect.size.y))
	
	viewport_texture.texture = ImageTexture.create_from_image(viewport_image)


func init_warning_scene() -> void:
	set_active_scene_from_packed(warning_scene)
	
	active_scene.finished.connect(_on_warning_scene_finished)
	
	add_child(active_scene)


func init_title_scene() -> void:
	set_active_scene_from_packed(title_scene)
	
	active_scene.new_game_pressed.connect(_on_title_new_game_pressed)
	active_scene.continue_pressed.connect(_on_title_continue_pressed)
	active_scene.night_six_pressed.connect(_on_title_night_six_pressed)
	active_scene.custom_night_pressed.connect(_on_title_custom_night_pressed)
	active_scene.deleted_save.connect(_on_title_deleted_save)
	add_child(active_scene)


func init_new_game_intro_scene() -> void:
	capture_screen()
	viewport_texture.show()
	
	var new_scene := new_game_intro_scene.instantiate()
	
	active_scene.get_sound().reparent(new_scene)
	
	new_scene.faded_in.connect(_on_new_game_intro_faded_in)
	new_scene.finished.connect(_on_new_game_intro_finished)
	
	set_active_scene_from_node(new_scene)
	
	add_child(active_scene)

func init_night_intro_scene() -> void:
	set_active_scene_from_packed(night_intro_scene)
	
	active_scene.finished.connect(_on_night_intro_finished)
	
	add_child(active_scene)


func init_game_scene() -> void:
	set_active_scene_from_packed(game_scene)
	
	active_scene.night_completed.connect(_on_game_night_completed)
	active_scene.game_over.connect(_on_game_over)
	active_scene.golden_freddy_got_you.connect(_on_golden_freddy_got_you)
	add_child(active_scene)


func init_night_outro_scene() -> void:
	if Global.freddy.ai_level == 20 \
	and Global.foxy.ai_level == 20 \
	and Global.bonnie.ai_level == 20 \
	and Global.chica.ai_level == 20:
		Global.beat_max_mode = true
	
	save_data.save_game()
	
	capture_screen()
	viewport_texture.show()
	
	var new_scene: Node = night_outro_scene.instantiate()
	
	new_scene.faded_in.connect(_on_night_outro_faded_in)
	new_scene.finished.connect(_on_night_outro_finished)
	
	set_active_scene_from_node(new_scene)
	
	add_child(active_scene)


func init_game_over_scene() -> void:
	set_active_scene_from_packed(game_over_scene)
	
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
	new_scene.easter_egg.connect(_on_golden_freddy_got_you)
	
	set_active_scene_from_node(new_scene)
	
	add_child(active_scene)


func init_the_end_scene() -> void:
	set_active_scene_from_packed(the_end_scene)
	
	active_scene.faded_in.connect(_on_the_end_faded_in)
	active_scene.finished.connect(_on_the_end_finished)
	
	add_child(active_scene)


func init_the_end_2_scene() -> void:
	set_active_scene_from_packed(the_end_2_scene)
	
	active_scene.faded_in.connect(_on_the_end_2_faded_in)
	active_scene.finished.connect(_on_the_end_2_finished)
	
	add_child(active_scene)


func init_the_end_3_scene() -> void:
	set_active_scene_from_packed(the_end_3_scene)
	
	active_scene.faded_in.connect(_on_the_end_3_faded_in)
	active_scene.finished.connect(_on_the_end_3_finished)
	
	add_child(active_scene)


func _on_warning_scene_finished() -> void:
	init_title_scene()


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


func _on_title_deleted_save() -> void:
	init_warning_scene()


func _on_new_game_intro_faded_in() -> void:
	viewport_texture.hide()


func _on_new_game_intro_finished() -> void:
	init_night_intro_scene()


func _on_night_intro_finished() -> void:
	init_game_scene()


func _on_game_night_completed() -> void:
	if Global.night_number > Global.highest_night:
		Global.highest_night = Global.night_number
	
	init_night_outro_scene()


func _on_night_outro_faded_in() -> void:
	viewport_texture.hide()


func _on_night_outro_finished() -> void:
	Global.night_number += 1
	
	match Global.night_number:
		1, 2, 3, 4, 5:
			init_night_intro_scene()
		6:
			init_the_end_scene()
		7:
			init_the_end_2_scene()
		8:
			init_the_end_3_scene()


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


func _on_the_end_faded_in() -> void:
	pass


func _on_the_end_finished() -> void:
	init_title_scene()


func _on_the_end_2_faded_in() -> void:
	pass


func _on_the_end_2_finished() -> void:
	init_title_scene()


func _on_the_end_3_faded_in() -> void:
	pass


func _on_the_end_3_finished() -> void:
	init_title_scene()


func _on_golden_freddy_got_you() -> void:
	set_active_scene_from_packed(golden_freddy_jumpscare_scene)
	add_child(active_scene)
