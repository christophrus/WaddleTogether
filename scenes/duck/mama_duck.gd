extends CharacterBody3D

enum MoveMode { WADDLE, SWIM }

const GRAVITY := 20.0
const RIPPLE_SCENE := preload("res://scenes/environment/water_ripple.tscn")
const RIPPLE_INTERVAL := 0.5

@export var waddle_speed := 3.0
@export var swim_speed := 2.2
@export var accel := 10.0
@export var turn_speed := 8.0
@export var waddle_amplitude := 0.08
@export var waddle_frequency := 4.0
@export var swim_depth := 0.15
@export var wade_depth := 0.15

@onready var model: Node3D = $ModelRoot
@onready var visual_root: Node3D = $ModelRoot/VisualRoot
@onready var quack_audio: AudioStreamPlayer3D = $QuackAudio
@onready var peck_area: Area3D = $ModelRoot/PeckArea
@onready var eat_particles: GPUParticles3D = $ModelRoot/EatParticles
@onready var eat_audio: AudioStreamPlayer3D = $EatAudio
@onready var splash_audio: AudioStreamPlayer3D = $SplashAudio
@onready var ground_ray: RayCast3D = $GroundRay
@onready var step_audio: AudioStreamPlayer3D = $StepAudio
@onready var paddle_audio: AudioStreamPlayer3D = $PaddleAudio

var camera_rig: Node3D
var waddle_phase := 0.0
var trail := DuckTrail.new()

var move_mode := MoveMode.WADDLE
var in_water_area := false
var water_surface_y := 0.0
var ripple_timer := 0.0
var last_step_index := 0

func _spawn_ripple() -> void:
	ripple_timer = RIPPLE_INTERVAL
	var ripple: Node3D = RIPPLE_SCENE.instantiate()
	ripple.position = Vector3(global_position.x, water_surface_y + 0.08, global_position.z)
	get_parent().add_child(ripple)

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

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := Vector3.ZERO
	if camera_rig:
		dir = camera_rig.global_transform.basis * Vector3(input.x, 0, input.y)
	dir.y = 0.0
	dir = dir.normalized() * input.length()

	_update_move_mode()
	var speed := swim_speed if move_mode == MoveMode.SWIM else waddle_speed
	velocity.x = move_toward(velocity.x, dir.x * speed, accel * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, accel * delta)

	if move_mode == MoveMode.SWIM:
		velocity.y = ((water_surface_y - swim_depth) - global_position.y) * 6.0
		ripple_timer -= delta
		if ripple_timer <= 0.0:
			_spawn_ripple()
	elif is_on_floor():
		velocity.y = -0.1
	else:
		velocity.y -= GRAVITY * delta

	move_and_slide()
	trail.record(global_position)

	if dir.length_squared() > 0.001:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), turn_speed * delta)

	waddle_phase += velocity.length() * waddle_frequency * delta
	model.rotation.z = sin(waddle_phase) * waddle_amplitude
	_update_step_sound()

func _update_step_sound() -> void:
	# waddle_phase only advances while moving, so a half-cycle crossing
	# doubles as a natural "is actually moving" gate.
	var idx := int(floor(waddle_phase / PI))
	if idx == last_step_index:
		return
	last_step_index = idx
	var player := paddle_audio if move_mode == MoveMode.SWIM else step_audio
	if player.stream:
		player.pitch_scale = randf_range(0.9, 1.1)
		player.play()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("peck"):
		peck()
	elif event.is_action_pressed("quack"):
		quack()

func peck() -> void:
	var tw := create_tween()
	tw.tween_property(model, "rotation:x", deg_to_rad(-30), 0.15)
	tw.tween_property(model, "rotation:x", 0.0, 0.25)
	await get_tree().create_timer(0.15).timeout
	if not is_inside_tree():
		return
	_try_eat()

func _try_eat() -> void:
	var closest: FoodItem = null
	var closest_dist := INF
	for area in peck_area.get_overlapping_areas():
		if area is FoodItem:
			var d := global_position.distance_to(area.global_position)
			if d < closest_dist:
				closest_dist = d
				closest = area
	if not closest:
		return
	if closest.food_type:
		var mat := eat_particles.process_material as ParticleProcessMaterial
		if mat:
			mat.color = closest.food_type.particle_color
		if closest.food_type.eat_sound:
			eat_audio.stream = closest.food_type.eat_sound
			eat_audio.pitch_scale = randf_range(0.9, 1.1)
			eat_audio.play()
	closest.consume(self)
	eat_particles.restart()

func quack() -> void:
	if quack_audio.stream:
		quack_audio.play()
	var tw := create_tween()
	tw.tween_property(visual_root, "scale", Vector3(1.15, 0.85, 1.15), 0.08)
	tw.tween_property(visual_root, "scale", Vector3.ONE, 0.15)
	Events.mama_quacked.emit(global_position)
