class_name FoodItem
extends Area3D

@export var food_type: FoodType
signal consumed(item: FoodItem)

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
	if food_type and food_type.mesh:
		mesh_instance.mesh = food_type.mesh
	var base_y := position.y
	var tw := create_tween().set_loops()
	tw.tween_property(self, "position:y", base_y + 0.08, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "position:y", base_y, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func consume(eater: Node3D) -> void:
	Events.food_eaten.emit(food_type, eater)
	consumed.emit(self)
	set_deferred("monitorable", false)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3.ZERO, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)
