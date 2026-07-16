extends Node3D

const DUCKLING_SCENE := preload("res://scenes/duck/duckling.tscn")
const DISTRACTION_SCENE := preload("res://scenes/environment/distraction_point.tscn")
const BUG_SPAWNER_SCENE := preload("res://scenes/food/food_spawner_bugs.tscn")
const SEED_SPAWNER_SCENE := preload("res://scenes/food/food_spawner_seeds.tscn")
const DUCKLING_COUNT := 4
const DISTRACTION_POSITIONS := [Vector3(3, 0.5, -2), Vector3(-3, 0.5, 2)]

@onready var mama: CharacterBody3D = $MamaDuck
@onready var camera_rig: Node3D = $CameraRig

func _ready() -> void:
	mama.camera_rig = camera_rig
	camera_rig.target = mama
	camera_rig.global_position = mama.global_position + Vector3(0, 1.0, 0)
	_spawn_ducklings()
	_spawn_distraction_points()
	_spawn_food()

func _spawn_ducklings() -> void:
	for i in DUCKLING_COUNT:
		var duckling: CharacterBody3D = DUCKLING_SCENE.instantiate()
		duckling.name = "Duckling%d" % i
		duckling.follow_index = i
		duckling.mama = mama
		add_child(duckling)
		duckling.global_position = mama.global_position + Vector3(0, 0, 0.8 * (i + 1))
		GameState.ducklings.append(duckling)

func _spawn_distraction_points() -> void:
	for pos in DISTRACTION_POSITIONS:
		var point: Area3D = DISTRACTION_SCENE.instantiate()
		# Position BEFORE add_child: the point's _ready() anchors its
		# hover tween to the position it has at that moment.
		point.position = pos
		add_child(point)

func _spawn_food() -> void:
	add_child(BUG_SPAWNER_SCENE.instantiate())
	add_child(SEED_SPAWNER_SCENE.instantiate())
