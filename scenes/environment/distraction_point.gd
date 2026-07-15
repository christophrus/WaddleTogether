extends Area3D

func _ready() -> void:
	add_to_group("distraction")
	var start_pos := position
	var tw := create_tween().set_loops()
	tw.tween_property(self, "position", start_pos + Vector3(0.6, 0.3, 0), 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "position", start_pos, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "position", start_pos + Vector3(-0.6, 0.3, 0.4), 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "position", start_pos, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
