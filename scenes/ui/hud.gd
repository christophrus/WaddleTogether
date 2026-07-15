extends CanvasLayer

@onready var duckling_label: Label = $DucklingLabel
@onready var food_label: Label = $FoodLabel
@onready var session_panel: Control = $SessionPanel
@onready var next_day_button: Button = $SessionPanel/VBoxContainer/NextDayButton

var lost_count := 0

func _ready() -> void:
	Events.duckling_lost.connect(_on_duckling_lost)
	Events.duckling_found.connect(_on_duckling_found)
	Events.food_eaten.connect(_on_food_eaten)
	Events.session_goal_reached.connect(_on_session_goal_reached)
	next_day_button.pressed.connect(_on_next_day_pressed)
	session_panel.visible = false
	_update_duckling_label()
	_update_food_label()

func _on_duckling_lost(_duckling: Node3D) -> void:
	lost_count += 1
	_update_duckling_label()

func _on_duckling_found(_duckling: Node3D) -> void:
	lost_count = max(lost_count - 1, 0)
	_update_duckling_label()

func _on_food_eaten(_food_type: FoodType, _eater: Node3D) -> void:
	_update_food_label()

func _on_session_goal_reached() -> void:
	session_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_next_day_pressed() -> void:
	GameState.food_collected = 0
	session_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_food_label()

func _update_duckling_label() -> void:
	var total := GameState.ducklings.size()
	duckling_label.text = "🐤 %d/%d" % [total - lost_count, total]

func _update_food_label() -> void:
	food_label.text = "🌾 %d/%d" % [GameState.food_collected, GameState.session_goal]
