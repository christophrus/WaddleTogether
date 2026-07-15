extends Node3D

@export var mouse_sensitivity := 0.003
@export var gamepad_sensitivity := 2.5
@export var follow_speed := 10.0
@export var pitch_min := -60.0
@export var pitch_max := 10.0

@onready var pitch_node: Node3D = $Pitch

var target: Node3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_pitch(-event.relative.y * mouse_sensitivity)
	elif event.is_action_pressed("pause"):
		var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if captured else Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	var cam_x := Input.get_axis("camera_left", "camera_right")
	var cam_y := Input.get_axis("camera_up", "camera_down")
	if cam_x != 0.0 or cam_y != 0.0:
		rotate_y(-cam_x * gamepad_sensitivity * delta)
		_pitch(-cam_y * gamepad_sensitivity * delta)
	if target:
		global_position = global_position.lerp(target.global_position + Vector3(0, 1.0, 0), follow_speed * delta)

func _pitch(amount: float) -> void:
	pitch_node.rotation.x = clamp(pitch_node.rotation.x + amount, deg_to_rad(pitch_min), deg_to_rad(pitch_max))
