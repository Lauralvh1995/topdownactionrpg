extends Node3D

@export var camera_raycast : ShapeCast3D
@export var camera_target : Node3D
@export var camera_offset : float = 0.01


func _process(delta: float) -> void:
	camera_target.rotation = get_parent_node_3d().rotation
	if camera_raycast.is_colliding():
		var closest_collision_point = camera_raycast.get_collision_point(0)
		for index in camera_raycast.get_collision_count():
			if (global_position-camera_raycast.get_collision_point(index)).length() <= (global_position-closest_collision_point).length():
				closest_collision_point = camera_raycast.get_collision_point(index)
		camera_target.global_position.y = closest_collision_point.y + camera_offset
		
	else:
		camera_target.global_position.y = global_position.y + camera_raycast.target_position.y + camera_offset
		print("Where did the floor go?")
