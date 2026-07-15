extends Node

var food_collected: int = 0
var ducklings: Array[Node3D] = []
var session_goal: int = 10

func _ready() -> void:
	Events.food_eaten.connect(_on_food_eaten)

func _on_food_eaten(_type: FoodType, _eater: Node3D) -> void:
	food_collected += 1
	if food_collected >= session_goal:
		Events.session_goal_reached.emit()
