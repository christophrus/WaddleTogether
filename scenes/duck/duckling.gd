extends CharacterBody3D

enum State { FOLLOWING, DISTRACTED, FEEDING, LOST, RETURNING }
enum MoveMode { WADDLE, SWIM }

const GRAVITY := 20.0
const MOVE_ACCEL := 10.0
const TURN_SPEED := 8.0
const RIPPLE_SCENE := preload("res://scenes/environment/water_ripple.tscn")
const RIPPLE_INTERVAL := 0.7

@export var follow_index := 0
@export var line_spacing := 0.8
@export var base_speed := 3.0
@export var speed_multiplier := 1.3
@export var arrive_deadzone := 0.3
@export var lost_distance := 12.0
@export var return_arrive_distance := 2.0
@export var hear_radius := 15.0
@export var mama_near_distance := 6.0
@export var swim_speed_multiplier := 0.75
@export var swim_depth := 0.1
@export var wade_depth := 0.15

var mama: CharacterBody3D
var state: State = State.FOLLOWING
var lateral_offset := randf_range(-0.25, 0.25)
var speed_jitter := randf_range(0.9, 1.1)
var wander_time := 0.0
var distraction_target: Node3D
var distraction_timer := 0.0
var peep_accumulator := 0.0

var move_mode := MoveMode.WADDLE
var in_water_area := false
var water_surface_y := 0.0
var ripple_timer := randf_range(0.0, 0.7)

func _spawn_ripple() -> void:
	ripple_timer = RIPPLE_INTERVAL
	var ripple: Node3D = RIPPLE_SCENE.instantiate()
	ripple.position = Vector3(global_position.x, water_surface_y + 0.08, global_position.z)
	ripple.scale_factor = 0.6
	get_parent().add_child(ripple)

@onready var model: Node3D = $ModelRoot
@onready var notice_area: Area3D = $NoticeArea
@onready var peep_audio: AudioStreamPlayer3D = $PeepAudio
@onready var splash_audio: AudioStreamPlayer3D = $SplashAudio
@onready var ground_ray: RayCast3D = $GroundRay

func _ready() -> void:
	Events.mama_quacked.connect(_on_mama_quacked)
	notice_area.area_entered.connect(_on_notice_area_entered)

func set_water_context(entered: bool, surface_y: float) -> void:
	in_water_area = entered
	water_surface_y = surface_y

func _update_move_mode() -> void:
	var new_mode := MoveMode.WADDLE
	if in_water_area:
		if ground_ray.is_colliding():
			var ground_y: float = ground_ray.get_collision_point().y
			if water_surface_y - ground_y > wade_depth:
				new_mode = MoveMode.SWIM
		else:
			new_mode = MoveMode.SWIM
	if new_mode != move_mode:
		move_mode = new_mode
		if move_mode == MoveMode.SWIM and splash_audio.stream:
			splash_audio.play()

func _effective_speed(base_speed_value: float) -> float:
	return base_speed_value * swim_speed_multiplier if move_mode == MoveMode.SWIM else base_speed_value

func _physics_process(delta: float) -> void:
	wander_time += delta
	_update_move_mode()
	match state:
		State.FOLLOWING:
			_process_following(delta)
		State.DISTRACTED:
			_process_distracted(delta)
		State.LOST:
			_process_lost(delta)
		State.RETURNING:
			_process_returning(delta)
		State.FEEDING:
			pass

	_apply_vertical_motion(delta)
	move_and_slide()
	_face_velocity(delta)

func _apply_vertical_motion(delta: float) -> void:
	if move_mode == MoveMode.SWIM:
		velocity.y = ((water_surface_y - swim_depth) - global_position.y) * 6.0
		ripple_timer -= delta
		if ripple_timer <= 0.0:
			_spawn_ripple()
	elif is_on_floor():
		velocity.y = -0.1
	else:
		velocity.y -= GRAVITY * delta

func _face_velocity(delta: float) -> void:
	var flat := Vector3(velocity.x, 0, velocity.z)
	if flat.length() > 0.2:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-flat.x, -flat.z), TURN_SPEED * delta)

func _move_toward_point(target: Vector3, speed: float, delta: float) -> void:
	var to_target := target - global_position
	to_target.y = 0.0
	if to_target.length() < arrive_deadzone:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_ACCEL * delta)
		velocity.z = move_toward(velocity.z, 0.0, MOVE_ACCEL * delta)
		return
	var dir := to_target.normalized()
	velocity.x = move_toward(velocity.x, dir.x * speed, MOVE_ACCEL * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, MOVE_ACCEL * delta)

func _sample_offset_target(dist: float) -> Vector3:
	var base: Vector3 = mama.trail.sample_behind(dist)
	var ahead: Vector3 = mama.trail.sample_behind(max(dist - 0.3, 0.0))
	var tangent: Vector3 = ahead - base
	tangent.y = 0.0
	if tangent.length() < 0.001:
		tangent = Vector3(0, 0, 1)
	tangent = tangent.normalized()
	var perp := Vector3(-tangent.z, 0, tangent.x)
	var wander := sin(wander_time * 1.3 + follow_index) * 0.1
	return base + perp * (lateral_offset + wander)

func _process_following(delta: float) -> void:
	if not mama:
		return
	var target := _sample_offset_target((follow_index + 1) * line_spacing)
	_move_toward_point(target, _effective_speed(base_speed * speed_multiplier * speed_jitter), delta)

func _on_notice_area_entered(area: Node) -> void:
	if state != State.FOLLOWING:
		return
	if area.is_in_group("distraction") and randf() < 0.5:
		_start_distraction(area)

func _start_distraction(point: Node3D) -> void:
	state = State.DISTRACTED
	distraction_target = point
	distraction_timer = randf_range(3.0, 6.0)
	Events.duckling_distracted.emit(self)

func _process_distracted(delta: float) -> void:
	if distraction_target:
		_move_toward_point(distraction_target.global_position, _effective_speed(base_speed * speed_jitter), delta)
	distraction_timer -= delta
	if global_position.distance_to(mama.global_position) > lost_distance:
		_become_lost()
	elif distraction_timer <= 0.0:
		state = State.RETURNING

func _become_lost() -> void:
	state = State.LOST
	velocity.x = 0.0
	velocity.z = 0.0
	peep_accumulator = 0.0
	Events.duckling_lost.emit(self)

func _process_lost(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, MOVE_ACCEL * delta)
	velocity.z = move_toward(velocity.z, 0.0, MOVE_ACCEL * delta)
	peep_accumulator -= delta
	if peep_accumulator <= 0.0:
		peep_accumulator = randf_range(1.5, 2.5)
		if peep_audio.stream:
			peep_audio.play()
	if global_position.distance_to(mama.global_position) <= mama_near_distance:
		state = State.RETURNING

func _on_mama_quacked(pos: Vector3) -> void:
	if state == State.DISTRACTED or state == State.LOST:
		if global_position.distance_to(pos) <= hear_radius:
			state = State.RETURNING

func _process_returning(delta: float) -> void:
	_move_toward_point(mama.global_position, _effective_speed(base_speed * speed_multiplier * speed_jitter), delta)
	if global_position.distance_to(mama.global_position) <= return_arrive_distance:
		_rejoin()

func _rejoin() -> void:
	state = State.FOLLOWING
	Events.duckling_found.emit(self)
	_hop()

func _hop() -> void:
	var tw := create_tween()
	tw.tween_property(model, "position:y", 0.3, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(model, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
