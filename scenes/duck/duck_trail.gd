class_name DuckTrail
extends RefCounted

const POINT_SPACING := 0.25
var points: Array[Vector3] = []
var max_points := 240

func record(pos: Vector3) -> void:
	if points.is_empty() or points[-1].distance_to(pos) >= POINT_SPACING:
		points.append(pos)
		if points.size() > max_points:
			points.pop_front()

func sample_behind(dist: float) -> Vector3:
	if points.is_empty():
		return Vector3.ZERO
	var acc := 0.0
	for i in range(points.size() - 1, 0, -1):
		var seg := points[i].distance_to(points[i - 1])
		if acc + seg >= dist:
			return points[i].lerp(points[i - 1], (dist - acc) / seg)
		acc += seg
	return points[0]
