extends Node3D
## Visible hiding volumes, clear exit sampling, and witnessed-entry memory.
var game: Node
var spots: Array[Node3D] = []
var current: Node3D
var transitioning := false
var transition: Tween
var old_camera := Vector3.ZERO
var old_flashlight := false
var entry_position := Vector3.ZERO
var p = preload("res://scripts/props.gd").new()
const Spot = preload("res://scripts/enemy/hiding_spot.gd")
func _ready() -> void:
	for data in game.main.hospital.get_meta("hiding_locker_poses",[[Vector3(-7.8,0,-6),PI/2],[Vector3(8,0,-2.4),-PI/2],[Vector3(3.5,0,-12.5),0.0],[Vector3(-7.8,0,-22),PI/2]]):
		var spot := Node3D.new()
		spot.set_script(Spot)
		spot.manager = self
		spot.position = data[0]
		spot.rotation.y = data[1]
		spot.name = "HidingLocker"+str(spots.size())
		add_child(spot)
		for x in [-0.48,0.48]:
			p.box(spot,"Side",Vector3(x,1.1,0),Vector3(0.06,2.2,0.9),"metal")
		p.box(spot,"Back",Vector3(0,1.1,-0.44),Vector3(1,2.2,0.06),"metal")
		p.box(spot,"Top",Vector3(0,2.2,0),Vector3(1,0.06,0.9),"metal")
		var front := p.group(spot,"Door",Vector3(-0.45,0,0.44))
		p.box(front,"Lower",Vector3(0.45,0.72,0),Vector3(0.9,1.44,0.05),"metal")
		p.box(front,"Upper",Vector3(0.45,1.95,0),Vector3(0.9,0.5,0.05),"metal")
		p.box(front,"Handle",Vector3(0.8,1.1,0.06),Vector3(0.04,0.2,0.06),"rust",false)
		p.text(spot,"HIDE / LOCKER",Vector3(0,1.9,0.49),0,20)
		spots.append(spot)
	# The real spaces beneath beds in 101 and the restricted room are usable.
	for data in game.main.hospital.get_meta("hiding_bed_poses",[[Vector3(-6.75,0,-10),1.0,"101"],[Vector3(4.25,0,-21.4),-1.0,"103"]]):
		var bed := Node3D.new()
		bed.set_script(Spot)
		bed.manager = self
		bed.name = "UnderBed"+data[2]
		bed.position = data[0]
		bed.approach = Vector3(data[1]*1.1,0.05,0)
		bed.interior = Vector3(0,0.05,0)
		bed.eye_height = 0.27
		bed.view_yaw = -data[1]*PI/2
		bed.label = "bed "+data[2]
		add_child(bed)
		p.box(bed,"InteractionRail",Vector3(data[1]*0.71,0.32,0),Vector3(0.08,0.4,1.2),"metal")
		p.text(bed,"HIDE / UNDER BED",Vector3(data[1]*0.76,0.45,0),data[1]*PI/2,16)
		spots.append(bed)

func toggle(spot: Node3D) -> String:
	if transitioning:
		return "Wait for the door."
	if current:
		return exit()
	var player = game.main.player
	if player.global_position.distance_to(spot.approach_position())>2.6:
		return "Move closer to the hiding place."
	if game.enemy.state != "Dormant" and game.enemy.can_see_player():
		game.enemy.witnessed_spot = spot
		game.enemy.last_known = spot.approach_position()
	current = spot
	entry_position = player.global_position
	old_camera = player.camera.rotation
	old_flashlight = player.flashlight_on
	player.flashlight_on = false
	player.flashlight.visible = false
	player.hidden = true
	player.hiding_spot = spot
	player.velocity = Vector3.ZERO
	player.collider.set_deferred("disabled",true)
	transitioning = true
	animate_door(spot,true)
	transition = create_tween()
	if spot.eye_height<0.5:
		# Lower beside the bed before sliding under its mattress.
		transition.tween_property(player.camera,"position:y",spot.eye_height,0.18)
		transition.tween_property(player,"global_position",spot.global_transform*spot.interior,0.3)
		transition.parallel().tween_property(player,"rotation:y",spot.global_rotation.y+spot.view_yaw,0.3)
		transition.parallel().tween_property(player.camera,"rotation",Vector3.ZERO,0.3)
	else:
		transition.set_parallel(true)
		transition.tween_property(player,"global_position",spot.global_transform*spot.interior,0.4)
		transition.tween_property(player,"rotation:y",spot.global_rotation.y+spot.view_yaw,0.4)
		transition.tween_property(player.camera,"position:y",spot.eye_height,0.4)
		transition.tween_property(player.camera,"rotation",Vector3.ZERO,0.4)
	transition.finished.connect(func(): transitioning=false; animate_door(spot,false))
	game.noise.emit_noise(spot.global_position,3.0,"hiding door")
	return "[E] Leave hiding place."

func animate_door(spot: Node3D, opened: bool) -> void:
	if spot.has_node("Door"):
		var tween := create_tween()
		tween.tween_property(spot.get_node("Door"),"rotation:y",-1.4 if opened else 0.0,0.25)

func safe_exit(spot: Node3D) -> Vector3:
	var player = game.main.player
	var candidates: Array[Vector3] = [spot.approach_position(),entry_position]
	for i in range(8):
		candidates.append(spot.approach_position()+Vector3(cos(i*TAU/8),0,sin(i*TAU/8))*0.9)
	for point in candidates:
		point.y = 0.05
		var query := PhysicsShapeQueryParameters3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.29
		capsule.height = 1.7
		query.shape = capsule
		query.collision_mask = 5
		query.exclude = [player.get_rid()]
		query.transform = Transform3D(Basis.IDENTITY,point+Vector3.UP*0.86)
		if get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			return point
	return Vector3.INF

func exit() -> String:
	if not current or transitioning:
		return "Wait for the door."
	var point := safe_exit(current)
	if not point.is_finite():
		return "The way out is blocked. Wait or try again."
	var spot := current
	var player = game.main.player
	transitioning = true
	animate_door(spot,true)
	transition = create_tween()
	if spot.eye_height<0.5:
		transition.tween_property(player,"global_position",point,0.3)
		transition.parallel().tween_property(player.camera,"rotation",old_camera,0.3)
		transition.tween_property(player.camera,"position:y",1.57,0.18)
	else:
		transition.set_parallel(true)
		transition.tween_property(player,"global_position",point,0.4)
		transition.tween_property(player.camera,"position:y",1.57,0.4)
		transition.tween_property(player.camera,"rotation",old_camera,0.4)
	transition.finished.connect(func():
		player.hidden=false
		player.hiding_spot=null
		player.flashlight_on=old_flashlight
		player.collider.set_deferred("disabled",false)
		current=null
		transitioning=false
		animate_door(spot,false))
	game.noise.emit_noise(spot.global_position,3.0,"hiding door")
	return ""

func reset() -> void:
	if transition and transition.is_valid():
		transition.kill()
	current = null
	transitioning = false
	game.main.player.hidden = false
	game.main.player.hiding_spot = null
	game.main.player.collider.set_deferred("disabled",false)
	for spot in spots:
		if spot.has_node("Door"):
			spot.get_node("Door").rotation.y = 0
