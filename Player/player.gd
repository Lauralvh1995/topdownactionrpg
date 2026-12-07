extends CharacterBody3D
class_name Player

@export_category("Camera Settings")
@export var camera_mode : CameraMode.camera_mode = CameraMode.camera_mode.NORMAL
@export var locked_on_target : Node3D
@export var potential_lockon_targets : Array[Node3D]
@export var max_lockon_distance: float = 10.0
@export var camera : Node3D
@export var camera_target : Node3D

@export_category("State")
@export var fake_shadow_controller : Node3D
@export var state_machine : Node
@export var power_up_controller : PowerUpController
@export var animation_controller : AnimationController

@export_category("Movement Parameters")
@export var ACCELERATION : float = 5.0
@export var ROTATION_SPEED : float = 10.0
@export var MAX_DASHES_IN_AIR : int = 1
@export var DASH_SPEED : float = 10.0
@export var DASH_LENGTH : float = 0.2

@export var JUMP_PEAK_TIME : float = 0.5
@export var JUMP_FALL_TIME : float = 0.5
@export var JUMP_HEIGHT : float = 3.0
@export var JUMP_DISTANCE_AND_MOVEMENT_SPEED : float = 5.0
@export var COYOTE_TIME: float = 0.1

var speed : float = 5.0
var jump_velocity : float = 0.5
var jump_available : bool = true

var camera_forward : Vector3

var jump_gravity : float = ProjectSettings.get_setting("physics/3d/default_gravity")
var fall_gravity : float = ProjectSettings.get_setting("physics/3d/default_gravity")

var input_dir : Vector2
var rotated_dir : Vector3
var facing : Vector3
var dash_counter : int = 0

signal update_camera_mode(new_mode: CameraMode.camera_mode)

func _calculate_movement_parameters() -> void:
	jump_gravity = (2*JUMP_HEIGHT)/pow(JUMP_PEAK_TIME, 2)
	fall_gravity = (2*JUMP_HEIGHT)/pow(JUMP_FALL_TIME, 2)
	jump_velocity = jump_gravity * JUMP_PEAK_TIME
	speed = JUMP_DISTANCE_AND_MOVEMENT_SPEED/(JUMP_PEAK_TIME + JUMP_FALL_TIME)

func _ready() -> void:
	_calculate_movement_parameters()
	state_machine.initialize()

func _process(delta: float) -> void:
	input_dir = Input.get_vector("left", "right", "forward", "back").normalized()
	var direction = input_dir.rotated(-camera.global_rotation.y)
	rotated_dir = Vector3(direction.x, 0, direction.y)
	
	if has_input():
		match(camera_mode):
			CameraMode.camera_mode.STATIONARY:
				rotation.y = lerp_angle(rotation.y, atan2(-rotated_dir.x, -rotated_dir.z), delta * ROTATION_SPEED)
			CameraMode.camera_mode.NORMAL:
				rotation.y = lerp_angle(rotation.y, atan2(-rotated_dir.x, -rotated_dir.z), delta * ROTATION_SPEED)
			CameraMode.camera_mode.LOCKED_ON:
				var lock_vector = global_position - locked_on_target.global_position
				rotation.y = atan2(lock_vector.x, lock_vector.z)
			
		facing = -transform.basis.z
	
	handle_lockon_target()
	
	if Input.is_action_just_pressed("lock_on"):
		lock_on()

func coyote_timeout():
	jump_available = false

func has_input() -> bool:
	return Input.is_action_pressed("movement")

func just_dashed() -> void:
	dash_counter += 1

func can_dash() -> bool:
	var can_player_dash : bool = power_up_controller.has_powerup("Dash")
	if can_player_dash:
		if not is_on_floor():
			return can_dash_in_air()
		else:
			return can_player_dash
	else:
		return false

func can_dash_in_air() -> bool:
	return dash_counter < MAX_DASHES_IN_AIR

func landed() -> void:
	dash_counter = 0

func lock_on():
	if locked_on_target != null && camera_mode == CameraMode.camera_mode.NORMAL:
		camera_mode = CameraMode.camera_mode.LOCKED_ON
		update_camera_mode.emit(CameraMode.camera_mode.LOCKED_ON)
	elif camera_mode == CameraMode.camera_mode.LOCKED_ON:
		camera_mode = CameraMode.camera_mode.NORMAL
		update_camera_mode.emit(CameraMode.camera_mode.NORMAL)

func handle_lockon_target():
	match(camera_mode):
		CameraMode.camera_mode.NORMAL:
			_set_nearest_target()
		CameraMode.camera_mode.LOCKED_ON:
			if global_position.distance_to(locked_on_target.global_position) >= max_lockon_distance:
				camera_mode = CameraMode.camera_mode.NORMAL
				update_camera_mode.emit(CameraMode.camera_mode.NORMAL)

func _set_nearest_target():
	if potential_lockon_targets.is_empty():
		locked_on_target = null
		return
	
	var nearest_target
	for potential_target in potential_lockon_targets:
		if potential_target.global_position.distance_to(global_position) <= max_lockon_distance:
			if not locked_on_target:
				locked_on_target = potential_target
			else:
				if potential_target.global_position.distance_to(global_position) < locked_on_target.global_position.distance_to(global_position):
					locked_on_target = potential_target
