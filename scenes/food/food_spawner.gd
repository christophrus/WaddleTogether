extends Node3D

const FOOD_ITEM_SCENE := preload("res://scenes/food/food_item.tscn")

@export var food_type: FoodType
@export var max_active := 5
@export var respawn_delay := 8.0

var slots: Array[Marker3D] = []
var occupied: Dictionary = {}
var active_count := 0

func _ready() -> void:
	for child in get_children():
		if child is Marker3D:
			slots.append(child)
	for i in max_active:
		_spawn_at_random_slot()

func _spawn_at_random_slot() -> void:
	if active_count >= max_active:
		return
	var free_slots: Array[Marker3D] = []
	for slot in slots:
		if not occupied.has(slot):
			free_slots.append(slot)
	if free_slots.is_empty():
		return
	var slot: Marker3D = free_slots[randi() % free_slots.size()]
	occupied[slot] = true

	var item: FoodItem = FOOD_ITEM_SCENE.instantiate()
	item.food_type = food_type
	# Set the local position BEFORE add_child: _ready() anchors the idle
	# bob tween to position.y, so placing afterwards would leave the tween
	# anchored at y=0 and drag the item down there (e.g. under the water).
	item.position = to_local(slot.global_position)
	add_child(item)
	active_count += 1
	item.consumed.connect(_on_item_consumed.bind(slot))

func _on_item_consumed(_item: FoodItem, slot: Marker3D) -> void:
	occupied.erase(slot)
	active_count -= 1
	var timer := get_tree().create_timer(respawn_delay)
	timer.timeout.connect(_spawn_at_random_slot)
