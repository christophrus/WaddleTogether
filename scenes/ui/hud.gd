extends CanvasLayer

@onready var duckling_label: Label = $DucklingLabel

var lost_count := 0

func _ready() -> void:
	Events.duckling_lost.connect(_on_duckling_lost)
	Events.duckling_found.connect(_on_duckling_found)
	_update_label()

func _on_duckling_lost(_duckling: Node3D) -> void:
	lost_count += 1
	_update_label()

func _on_duckling_found(_duckling: Node3D) -> void:
	lost_count = max(lost_count - 1, 0)
	_update_label()

func _update_label() -> void:
	var total := GameState.ducklings.size()
	duckling_label.text = "🐤 %d/%d" % [total - lost_count, total]
