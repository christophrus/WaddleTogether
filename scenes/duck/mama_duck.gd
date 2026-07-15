extends CharacterBody3D

const GRAVITY := 20.0

@export var waddle_speed := 3.0
@export var accel := 10.0
@export var turn_speed := 8.0
@export var waddle_amplitude := 0.08
@export var waddle_frequency := 4.0

@onready var model: Node3D = $ModelRoot
@onready var quack_audio: AudioStreamPlayer3D = $QuackAudio
@onready var peck_area: Area3D = $ModelRoot/PeckArea
@onready var eat_particles: GPUParticles3D = $ModelRoot/EatParticles
@onready var eat_audio: AudioStreamPlayer3D = $EatAudio

var camera_rig: Node3D
var waddle_phase := 0.0
var trail := DuckTrail.new()

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := Vector3.ZERO
	if camera_rig:
		dir = camera_rig.global_transform.basis * Vector3(input.x, 0, input.y)
	dir.y = 0.0
	dir = dir.normalized() * input.length()

	velocity.x = move_toward(velocity.x, dir.x * waddle_speed, accel * delta)
	velocity.z = move_toward(velocity.z, dir.z * waddle_speed, accel * delta)

	if is_on_floor():
		velocity.y = -0.1
	else:
		velocity.y -= GRAVITY * delta

	move_and_slide()
	trail.record(global_position)

	if dir.length_squared() > 0.001:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), turn_speed * delta)

	waddle_phase += velocity.length() * waddle_frequency * delta
	model.rotation.z = sin(waddle_phase) * waddle_amplitude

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
	tw.tween_property(model, "scale", Vector3(1.15, 0.85, 1.15), 0.08)
	tw.tween_property(model, "scale", Vector3.ONE, 0.15)
	Events.mama_quacked.emit(global_position)
