extends CharacterBody3D
## Phase-one controller. All speeds are metres per second.
signal status_changed
signal died
signal damage_received(amount: float)

const WALK_SPEED := 3.2
const SPRINT_SPEED := 5.6
const CROUCH_SPEED := 1.65
var invert_y := false
var reduced_shake := true
var battery_drain_multiplier := 1.0
var last_damage_cause := "Injury"
var sensitivity := 0.0022
var head_bob := true
var health := 100.0
var stamina := 100.0
var battery := 100.0
var flashlight_on := true
var beam_energy := 2.8
var beam_range := 19.0
var reduced_flashing := true
var active := false
var camera: Camera3D
var flashlight: SpotLight3D
var shape: CapsuleShape3D
var collider: CollisionShape3D
var bob_time := 0.0
var standing_height := 1.7
var crouched := false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var damage_recovery := 0.0
var hidden := false
var hiding_spot: Node3D
var noise: Node
var audio_feedback: Node
var foot_distance := 0.0

func take_damage(amount: float, cause: String = "Injury") -> bool:
	if health <= 0 or amount <= 0 or damage_recovery > 0:
		return false
	last_damage_cause=cause
	damage_received.emit(minf(health,amount))
	health = maxf(0,health-amount)
	damage_recovery = 1.1
	status_changed.emit()
	if health <= 0:
		died.emit()
	return true

func heal(amount: float) -> void:
	if health > 0:
		health = minf(100,health+maxf(0,amount))
		status_changed.emit()

func _ready() -> void:
	name = "Player"
	collision_layer = 2
	shape = CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = standing_height
	collider = CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = standing_height / 2.0
	add_child(collider)
	camera = Camera3D.new()
	camera.position.y = 1.57
	camera.fov = 76.0
	camera.near = 0.06
	add_child(camera)
	flashlight = SpotLight3D.new()
	flashlight.position = Vector3(0.16, -0.13, -0.12)
	flashlight.light_color = Color(0.88, 0.94, 1.0)
	flashlight.spot_range = beam_range
	flashlight.spot_angle = 34.0
	flashlight.spot_attenuation = 0.65
	flashlight.shadow_enabled = true
	camera.add_child(flashlight)

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if hidden:
			camera.rotation.y = clampf(camera.rotation.y-event.relative.x*sensitivity,-0.4,0.4)
			camera.rotation.x = clampf(camera.rotation.x-event.relative.y*sensitivity*(-1 if invert_y else 1),-0.3,0.3)
			return
		rotate_y(-event.relative.x * sensitivity)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * sensitivity * (-1 if invert_y else 1), -1.45, 1.45)
	if event.is_action_pressed("flashlight") and not hidden:
		flashlight_on = not flashlight_on
		status_changed.emit()

func can_stand() -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var standing := CapsuleShape3D.new()
	standing.radius = 0.28
	standing.height = standing_height
	query.shape = standing
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 0.87)
	query.exclude = [get_rid()]
	query.collision_mask = 1
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _physics_process(delta: float) -> void:
	if not active:
		return
	damage_recovery = maxf(0,damage_recovery-delta)
	if hidden:
		velocity = Vector3.ZERO
		stamina = minf(100,stamina+delta*17)
		flashlight.visible = false
		return
	crouched = Input.is_action_pressed("crouch") or (crouched and not can_stand())
	var height := 1.05 if crouched else standing_height
	shape.height = height
	collider.position.y = height / 2.0
	var input := Input.get_vector("left", "right", "forward", "back")
	var direction := global_basis * Vector3(input.x, 0, input.y)
	var sprint := Input.is_action_pressed("sprint") and not crouched and input.length() > 0.1 and stamina > 1.0
	var speed := CROUCH_SPEED if crouched else (SPRINT_SPEED if sprint else WALK_SPEED)
	stamina = clampf(stamina + (-23.0 if sprint else 17.0) * delta, 0, 100)
	velocity.x = move_toward(velocity.x, direction.x * speed, 15.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, 15.0 * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	move_and_slide()
	var moving := Vector2(velocity.x, velocity.z).length() > 0.2 and is_on_floor()
	if moving and noise:
		foot_distance += Vector2(velocity.x,velocity.z).length()*delta
		if foot_distance>1.5:
			foot_distance = 0
			noise.emit_noise(global_position,1.8 if crouched else (12.0 if sprint else 5.5),"footstep",self)
			if audio_feedback:
				audio_feedback.play_at("footstep",global_position,"Sound effects",-35 if crouched else (-21 if sprint else -28))
	if moving:
		bob_time += delta * (12.0 if sprint else 8.0)
	var bob := sin(bob_time) * 0.018 if head_bob and moving else 0.0
	camera.position.y = lerpf(camera.position.y, height - 0.13 + bob, 12.0 * delta)
	flashlight.rotation.y = lerp_angle(flashlight.rotation.y, -input.x * 0.025, delta * 8.0)
	if flashlight_on and battery > 0:
		battery = maxf(0, battery - delta * 0.09 * battery_drain_multiplier)
	flashlight.visible = flashlight_on and battery > 0
	var flicker := 1.0
	if battery < 15 and not reduced_flashing:
		flicker = 0.65 + 0.35 * sin(Time.get_ticks_msec() * 0.027)
	flashlight.light_energy = beam_energy * flicker
	flashlight.spot_range = beam_range
	status_changed.emit()
	camera.rotation.z = 0.0 if reduced_shake else sin(damage_recovery*35)*minf(0.008,damage_recovery*0.008)
	if position.y < -5:
		position = Vector3(0, 0.1, 4)
		velocity = Vector3.ZERO
