extends Node3D

@export var follow_target : Node3D
@export var height_offset : float = 1
@export var drag : float = 20
@export var dampen_speed : float = 0.1
@export_range (0.0, 1) var mouse_sensitivity : float = 0.01
@export_range (0.0, 90.0) var tilt_limit : float = 70

var x_target : float = 0.0
var y_target : float = 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		x_target -= event.relative.y * mouse_sensitivity
		y_target -= event.relative.x * mouse_sensitivity
	elif event.is_action("camera_movement"):
		x_target -= Input.get_axis("camera_movement_neg_x", "camera_movement_pos_x") * mouse_sensitivity
		y_target -= Input.get_axis("camera_movement_neg_y", "camera_movement_pos_y") * mouse_sensitivity


func _process(delta: float) -> void:
	rotation.x = lerp_angle(rotation.x, x_target, dampen_speed)
	rotation.y = lerp_angle(rotation.y, y_target, dampen_speed)
	rotation.x = clampf(rotation.x, -deg_to_rad(tilt_limit), deg_to_rad(tilt_limit))
	global_position.x = lerp(global_position.x, follow_target.global_position.x, drag * delta)
	global_position.z = lerp(global_position.z, follow_target.global_position.z, drag * delta)
	global_position.y = lerp(global_position.y, follow_target.global_position.y + height_offset, drag * delta)
	
