extends CanvasLayer

@onready var duckling_label: Label = $DucklingLabel
@onready var food_label: Label = $FoodLabel
@onready var session_panel: Control = $SessionPanel
@onready var next_day_button: Button = $SessionPanel/VBoxContainer/NextDayButton
@onready var title_label: Label = $TitleLabel
@onready var lost_indicator: Label = $LostIndicator

var lost_count := 0
var lost_ducklings: Array[Node3D] = []

func _ready() -> void:
	Events.duckling_lost.connect(_on_duckling_lost)
	Events.duckling_found.connect(_on_duckling_found)
	Events.food_eaten.connect(_on_food_eaten)
	Events.session_goal_reached.connect(_on_session_goal_reached)
	next_day_button.pressed.connect(_on_next_day_pressed)
	session_panel.visible = false
	lost_indicator.visible = false
	_update_duckling_label()
	_update_food_label()
	_fade_title()

func _fade_title() -> void:
	var tw := create_tween()
	tw.tween_interval(3.0)
	tw.tween_property(title_label, "modulate:a", 0.0, 1.5)
	tw.tween_callback(func() -> void: title_label.visible = false)

func _process(_delta: float) -> void:
	_update_lost_indicator()

func _update_lost_indicator() -> void:
	lost_ducklings = lost_ducklings.filter(func(d: Node3D) -> bool: return is_instance_valid(d))
	if lost_ducklings.is_empty():
		lost_indicator.visible = false
		return
	var cam := get_viewport().get_camera_3d()
	if not cam:
		lost_indicator.visible = false
		return
	var target_pos: Vector3 = lost_ducklings[0].global_position + Vector3(0, 0.4, 0)
	var screen_size := get_viewport().get_visible_rect().size
	var behind := cam.is_position_behind(target_pos)
	var sp := cam.unproject_position(target_pos)
	var margin := 60.0
	var on_screen := not behind \
		and sp.x > margin and sp.x < screen_size.x - margin \
		and sp.y > margin and sp.y < screen_size.y - margin
	if on_screen:
		lost_indicator.visible = false
		return
	if behind:
		sp = screen_size - sp
	sp.x = clampf(sp.x, margin, screen_size.x - margin)
	sp.y = clampf(sp.y, margin, screen_size.y - margin)
	lost_indicator.position = sp - lost_indicator.size * 0.5
	lost_indicator.visible = true

func _on_duckling_lost(duckling: Node3D) -> void:
	lost_count += 1
	if not lost_ducklings.has(duckling):
		lost_ducklings.append(duckling)
	_update_duckling_label()

func _on_duckling_found(duckling: Node3D) -> void:
	lost_count = max(lost_count - 1, 0)
	lost_ducklings.erase(duckling)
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
