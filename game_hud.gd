class_name GameHUD
extends Control

@export var usage_meter_frames: Array[Texture2D]

@onready var monitor_flipper: Area2D = $MonitorFlipper
@onready var reenable_monitor_flipper: Area2D = $ReenableMonitorFlipper
@onready var night_number: Label = $NightNumber/Number
@onready var usage_meter = $PowerDisplay/UsageMeter/Meter

signal flip_camera
signal shut_up_scott


func _ready() -> void:
	update_night_number()


func update_usage_meter(power_usage: int) -> void:
	if not usage_meter.visible:
		return
	
	if usage_meter_frames.size() == 0:
		return
	
	var frame_index = mini(power_usage - 1, usage_meter_frames.size() - 1)
	
	usage_meter.texture = usage_meter_frames[frame_index]


func update_power_left_counter() -> void:
	var percentage: float = (float(Global.power_left) / 999.0) * 100.0
	var percentage_round: int = int(roundf(percentage))
	
	$PowerDisplay/PowerLeftCounter/Percent.text = str(percentage_round, "%")


func update_time_display(hour_number: int) -> void:
	if hour_number == 0:
		$TimeDisplay/Hour.text = "12"
	else:
		$TimeDisplay/Hour.text = str(hour_number)


func update_night_number() -> void:
	night_number.text = str(Global.night_number)


func _on_monitor_flipper_mouse_entered() -> void:
	monitor_flipper.hide()
	reenable_monitor_flipper.show()
	flip_camera.emit()


func _on_reenable_monitor_flipper_mouse_entered() -> void:
	monitor_flipper.show()
	reenable_monitor_flipper.hide()


func _on_shut_up_scott_pressed() -> void:
	$ShutUpScott.hide()
	shut_up_scott.emit()


func _on_game_scott_is_finished() -> void:
	$ShutUpScott.hide()
