extends Node3D

@onready var mama: CharacterBody3D = $MamaDuck
@onready var camera_rig: Node3D = $CameraRig

func _ready() -> void:
	mama.camera_rig = camera_rig
	camera_rig.target = mama
	camera_rig.global_position = mama.global_position + Vector3(0, 1.0, 0)
