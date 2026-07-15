extends Node3D

@onready var swim_area: Area3D = $SwimArea
@onready var water_mesh: MeshInstance3D = $WaterMesh

func _ready() -> void:
	swim_area.body_entered.connect(_on_body_entered)
	swim_area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.has_method("set_water_context"):
		body.set_water_context(true, water_mesh.global_position.y)

func _on_body_exited(body: Node3D) -> void:
	if body.has_method("set_water_context"):
		body.set_water_context(false, water_mesh.global_position.y)
