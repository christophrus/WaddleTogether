extends MeshInstance3D

@export var scale_factor := 1.0

func _ready() -> void:
	# Unique material per ripple so the fade doesn't affect other ripples.
	var mat: StandardMaterial3D = get_surface_override_material(0)
	if mat == null and mesh and mesh.surface_get_material(0):
		mat = mesh.surface_get_material(0).duplicate()
		set_surface_override_material(0, mat)
	scale = Vector3(0.3, 0.15, 0.3) * scale_factor
	var end_scale := Vector3(1.6, 0.15, 1.6) * scale_factor
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "scale", end_scale, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if mat:
		tw.tween_property(mat, "albedo_color:a", 0.0, 0.8)
	tw.chain().tween_callback(queue_free)
