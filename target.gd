extends CharacterBody3D
class_name Target

@onready var main_camera_rig: CameraController

func _ready() -> void:
	main_camera_rig = get_tree().get_first_node_in_group("MainCamera").get_parent().get_parent()


func _on_screen_entered() -> void:
	print("Hi")
	main_camera_rig.add_to_potential_lockon_targets(self)

func _on_screen_exited() -> void:
	print("bye")
	main_camera_rig.remove_from_potential_lockon_targets(self)
