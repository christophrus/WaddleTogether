extends Node

signal food_eaten(food_type: FoodType, eater: Node3D)
signal duckling_distracted(duckling: Node3D)
signal duckling_lost(duckling: Node3D)
signal duckling_found(duckling: Node3D)
signal mama_quacked(position: Vector3)
signal water_entered(body: Node3D)
signal water_exited(body: Node3D)
signal session_goal_reached
