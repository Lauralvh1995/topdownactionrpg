extends Node3D

@export var camera_raycast : RayCast3D
@export var camera_target : Node3D
@export var camera_offset : float = 0.01
@export var camera_mode : CameraMode.camera_mode = CameraMode.camera_mode.NORMAL
@export var camera_label : Label3D
@export_range (0.0, 1.0) var lock_on_distance_factor : float = 2.0/3.0

@onready var parent : CharacterBody3D

func _ready() -> void:
	parent = get_parent()

func _process(delta: float) -> void:
	camera_label.text = str(camera_target.global_position)
	match(camera_mode):
		CameraMode.camera_mode.NORMAL:
			if camera_raycast.is_colliding():
				camera_target.global_position = camera_raycast.get_collision_point()
				camera_target.global_position.y += camera_offset
			else:
				camera_target.global_position.y = global_position.y + camera_raycast.target_position.y + camera_offset
				print("Where did the floor go?")
		CameraMode.camera_mode.LOCKED_ON:
			var dist_to_locked_on_target = parent.global_position.distance_to(parent.locked_on_target.global_position) * lock_on_distance_factor
			camera_target.global_position = parent.global_position + parent.global_position.direction_to(parent.locked_on_target.global_position) * dist_to_locked_on_target 

func update_camera_mode(new_mode : CameraMode.camera_mode):
	camera_mode = new_mode
	match(new_mode):
		CameraMode.camera_mode.NORMAL:
			camera_target.global_position = camera_raycast.get_collision_point()
			camera_target.global_position.y += camera_offset
		CameraMode.camera_mode.LOCKED_ON:
			var dist_to_locked_on_target = parent.global_position.distance_to(parent.locked_on_target.global_position) * lock_on_distance_factor
			camera_target.global_position = parent.global_position + parent.global_position.direction_to(parent.locked_on_target.global_position) * dist_to_locked_on_target 
	
