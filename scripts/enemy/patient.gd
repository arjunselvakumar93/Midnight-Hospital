extends CharacterBody3D
## Traditional finite-state AI. Sensors never read hidden positions as targets.
@export var patrol_speed := 1.35
@export var chase_speed := 4.2
@export var vision_distance := 13.0
@export var field_of_view := 110.0
@export var hearing_multiplier := 1.0
@export var search_duration := 9.0
@export var detection_sensitivity := 1.0
@export var attack_damage := 32.0
@export var attack_cooldown := 2.6
@export var attack_distance := 1.35
@export var debug_enabled := false
@export var activation_message := "A second set of footsteps. Stay quiet. Hiding places can conceal you."
@export var activation_frequency := 95.0
@export var step_frequency := 115.0
var game: Node
var state := "Dormant"
var state_time := 0.0
var detection := 0.0
var visible_player := false
var sensed_position := Vector3.ZERO
var perception_rate := 0.0
var last_known := Vector3.ZERO
var target := Vector3.ZERO
var witnessed_spot: Node3D
var agent: NavigationAgent3D
var model: Node3D
var paused := true
var grace := 0.0
var cooldown := 0.0
var lost_time := 0.0
var sensor_time := 0.0
var repath_time := 0.0
var stuck_time := 0.0
var attack_hit := false
var search_time := 0.0
var foot_distance := 0.0
var door_wait_time := 0.0
var exposing_hiding_place := false
var hiding_wait := 0.0
var rng := RandomNumberGenerator.new()
var history: Array[String] = ["Dormant"]
var patrol_points: Array[Vector3] = [Vector3(0,0,-22),Vector3(0,0,-12),Vector3(0,0,-2),Vector3(-4,0,0),Vector3(5.5,0,0),Vector3(-5.4,0,-9),Vector3(-5.3,0,-19),Vector3(5.4,0,-19),Vector3(5.4,0,-9)]

func _init() -> void:
	name = "ThePatient"

func _ready() -> void:
	if name.is_empty() or name.begins_with("@CharacterBody3D@"):name = "ThePatient"
	collision_layer = 0
	collision_mask = 3
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 2.1
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 1.05
	add_child(collision)
	agent = NavigationAgent3D.new()
	agent.radius = 0.34
	agent.height = 2.15
	agent.path_desired_distance = 0.45
	agent.target_desired_distance = 0.55
	add_child(agent)
	model = preload("res://scripts/enemy/patient_model.gd").new()
	add_child(model)
	rng.randomize()
	if game and game.noise:
		game.noise.emitted.connect(hear)
	debug_enabled = OS.get_cmdline_user_args().has("--enemy-debug")
	reset()

func reset() -> void:
	state = "Dormant"
	history = ["Dormant"]
	state_time = 0
	detection = 0
	visible_player = false
	witnessed_spot = null
	position = Vector3(0,0.05,-23)
	rotation.y = 0
	velocity = Vector3.ZERO
	collision_layer = 0
	model.hide()
	cooldown = 0
	lost_time = 0
	stuck_time = 0
	foot_distance = 0
	last_known = position
	target = position
	sensor_time = 0
	search_time = 0
	door_wait_time = 0
	exposing_hiding_place = false
	hiding_wait = 0

func activate() -> void:
	if state != "Dormant":
		return
	model.show()
	collision_layer = 4
	grace = 3.5
	change_state("Idle")
	game.flags.enemy_introduced = true
	game.notify(activation_message)
	game.feedback.world_cue(global_position,activation_frequency,0.6)
	if not game.main.player.reduced_flashing:
		var light: OmniLight3D = game.main.hospital.get_node_or_null("Lighting/FaultyFluorescent")
		if light:
			var tween := create_tween()
			tween.tween_property(light,"light_energy",0.15,0.3)
			tween.tween_property(light,"light_energy",0.7,0.8)

func change_state(next: String) -> void:
	if state == next:
		return
	state = next
	history.append(next)
	on_state_changed(next)
	if history.size()>64:
		history.pop_front()
	state_time = 0
	if next == "Attack":
		attack_hit = false
	if next == "Search":
		search_time = 0
		set_destination(last_known)
	if next == "Return":
		choose_patrol()

func on_state_changed(_next: String) -> void:
	pass

func set_destination(at: Vector3) -> void:
	if not game.navigation.synchronized:
		target = at
		return
	target = NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map,at)
	agent.target_position = target
	repath_time = 0.4

func choose_patrol() -> void:
	if game == null:
		return
	var chosen: Vector3 = patrol_points[rng.randi_range(0,patrol_points.size()-1)]
	var security_door = game.get_door("Securityoffice")
	if security_door and chosen.x < -2 and chosen.z > -4 and security_door.locked:
		chosen = Vector3(0,0,-2)
	var ward_door = game.get_door("Patient103")
	if ward_door and chosen.x > 2 and chosen.z < -14 and ward_door.locked:
		chosen = Vector3(0,0,-19)
	set_destination(chosen)

func clear_line(to: Vector3, include_player: bool = false) -> bool:
	var mask := 3 if include_player else 1
	var query := PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*1.8,to,mask,[get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or (include_player and hit.get("collider") == game.main.player)

func can_see_player() -> bool:
	var player = game.main.player
	if player.hidden or player.health<=0:
		return false
	var eye: Vector3 = player.global_position+Vector3.UP*(0.65 if player.crouched else 1.15)
	var delta: Vector3 = eye-(global_position+Vector3.UP*1.8)
	var distance := delta.length()
	if distance > vision_distance+(3.0 if player.flashlight_on and player.battery>0 else 0.0):
		return false
	var horizontal := Vector3(delta.x,0,delta.z).normalized()
	if distance>1.8 and (-global_basis.z).dot(horizontal)<cos(deg_to_rad(field_of_view*0.5)):
		return false
	return clear_line(eye,true)

func hear(at: Vector3, intensity: float, _kind: String, source: Node = null) -> void:
	if source == self or state in ["Dormant","Chase","Attack"] or paused:
		return
	var range_limit := intensity*hearing_multiplier
	if not clear_line(at+Vector3.UP):
		range_limit *= 0.45
	if global_position.distance_to(at)>range_limit:
		return
	last_known = at
	change_state("Suspicious")

func _physics_process(delta: float) -> void:
	if paused or state == "Dormant" or game.ended:
		return
	if not game.navigation.synchronized:
		return
	state_time += delta
	cooldown = maxf(0,cooldown-delta)
	grace = maxf(0,grace-delta)
	repath_time -= delta
	sensor_time -= delta
	if sensor_time<=0:
		visible_player = can_see_player() and grace<=0
		if visible_player:
			var player = game.main.player
			sensed_position = player.global_position
			var distance: float = global_position.distance_to(sensed_position)
			perception_rate = 1.0 if distance>4 else 2.5
			perception_rate *= (0.4 if player.crouched else 1.0)*(0.7 if player.velocity.length()<0.2 else 1.0)
			perception_rate *= game.visibility_at(sensed_position)+(0.55 if player.flashlight_on else 0.0)
		sensor_time = 0.12
	if game.main.player.hidden:
		visible_player = false
	if visible_player:
		detection = minf(1,detection+delta*perception_rate*detection_sensitivity)
		lost_time = 0
		if detection>=1:
			last_known = sensed_position
			if state != "Attack":
				change_state("Chase")
		elif detection>0.12 and state in ["Idle","Patrol","Return"]:
			last_known = sensed_position
			change_state("Suspicious")
	else:
		detection = maxf(0,detection-delta*0.3)
		lost_time += delta
	var desired := Vector3.ZERO
	var hold_for_hiding := false
	match state:
		"Idle":
			if state_time>rng_idle_duration():
				choose_patrol()
				change_state("Patrol")
		"Suspicious":
			turn_toward(last_known-global_position,delta)
			if state_time>0.65:
				set_destination(last_known)
				change_state("Investigate")
		"Patrol", "Return", "Investigate":
			desired = navigate(patrol_speed)
			if agent.is_navigation_finished():
				if state == "Investigate":
					change_state("Search")
				else:
					change_state("Idle")
		"Chase":
			if witnessed_spot and game.main.player.hidden:
				last_known = witnessed_spot.approach_position()
				hold_for_hiding = try_expose_hiding()
			if repath_time<=0:
				set_destination(last_known)
			desired = navigate(chase_speed)
			if can_attack() and cooldown<=0:
				change_state("Attack")
			elif lost_time>1.5 and not witnessed_spot:
				change_state("Search")
		"Search":
			search_time += delta
			desired = navigate(patrol_speed*0.8)
			if agent.is_navigation_finished() and repath_time<=0:
				set_destination(last_known+Vector3(rng.randf_range(-2,2),0,rng.randf_range(-2,2)))
				repath_time = 1.3
			if witnessed_spot and game.main.player.hidden:
				set_destination(witnessed_spot.approach_position())
				hold_for_hiding = try_expose_hiding()
			if search_time>search_duration:
				witnessed_spot = null
				change_state("Return")
		"Attack":
			turn_toward(last_known-global_position,delta)
			if state_time>=0.35 and not attack_hit:
				attack_hit = true
				cooldown = attack_cooldown
				if can_attack():
					game.main.player.take_damage(attack_damage,"The Patient")
					game.feedback.world_cue(global_position,85,0.15)
			if state_time>0.85:
				change_state("Chase" if visible_player else "Search")
	if exposing_hiding_place:
		hold_for_hiding = game.main.player.hidden
		if not game.main.player.hidden:
			exposing_hiding_place = false
	if hold_for_hiding:
		# Wait for the witnessed door animation instead of occupying its exit.
		desired = Vector3.ZERO
		velocity.x = 0
		velocity.z = 0
		hiding_wait += delta
		if hiding_wait>4:
			witnessed_spot = null
			exposing_hiding_place = false
			change_state("Return")
			hiding_wait = 0
	else:
		hiding_wait = 0
	velocity.x = move_toward(velocity.x,desired.x,delta*8)
	velocity.z = move_toward(velocity.z,desired.z,delta*8)
	velocity.y = -0.2 if is_on_floor() else velocity.y-9.8*delta
	var before := global_position
	move_and_slide()
	var distance_moved := Vector2(global_position.x-before.x,global_position.z-before.z).length()
	if desired.length()>0.2 and distance_moved<delta*0.1:
		stuck_time += delta
	else:
		stuck_time = 0
	if stuck_time>2.5:
		# Physical recovery chooses another target; it never changes position.
		last_known = global_position
		witnessed_spot = null
		change_state("Return")
		stuck_time = 0
	if desired.length()>0.2:
		turn_toward(desired,delta)
	foot_distance += distance_moved
	if foot_distance>(0.9 if distance_moved/maxf(delta,0.001)<2 else 1.5):
		foot_distance = 0
		step_sound()
	model.animate(delta,state,distance_moved/maxf(delta,0.001),state_time/0.85)

func step_sound() -> void:
	game.feedback.world_cue(global_position,step_frequency,0.06)

func rng_idle_duration() -> float:
	return 1.8

func navigate(speed: float) -> Vector3:
	if agent.is_navigation_finished():
		return Vector3.ZERO
	var next := agent.get_next_path_position()
	for door in get_tree().get_nodes_in_group("doors"):
		var center: Vector3 = door.global_transform*Vector3(0.75,0,0)
		if global_position.distance_to(center)<2.2 and absf(next.z-center.z)<1.0:
			if not door.locked and absf(door.leaf.rotation.y-deg_to_rad(door.open_angle))>0.03:
				if absf(door.target_angle)<0.1:
					door.interact(self)
				door_wait_time += get_physics_process_delta_time()
				if door_wait_time>3.5:
					change_state("Return")
					choose_patrol()
					door_wait_time = 0
				return Vector3.ZERO
	door_wait_time = 0
	var direction := next-global_position
	direction.y = 0
	return direction.normalized()*speed

func turn_toward(direction: Vector3, delta: float) -> void:
	if Vector2(direction.x,direction.z).length()>0.01:
		rotation.y = lerp_angle(rotation.y,atan2(-direction.x,-direction.z),minf(1,delta*5))

func can_attack() -> bool:
	var player = game.main.player
	return not player.hidden and player.health>0 and global_position.distance_to(player.global_position)<attack_distance and clear_line(player.global_position+Vector3.UP*0.9,true)

func try_expose_hiding() -> bool:
	if not witnessed_spot or global_position.distance_to(witnessed_spot.approach_position())>=1.5:
		return false
	if not game.hiding.transitioning and game.hiding.exit().is_empty():
		exposing_hiding_place = true
		witnessed_spot = null
	return true
