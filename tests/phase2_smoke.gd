extends SceneTree
var failures := 0
var main: Node3D
func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: ",label)
	else:
		push_error("FAIL: "+label)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame

func ray(a: Vector3, b: Vector3) -> Dictionary:
	return main.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1))

func run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await frames(3)
	var player = main.player
	# Geometry/controller regression with progression locks deliberately satisfied.
	main.session.inventory.add("security_key")
	main.session.submit_code("0317")
	check(get_nodes_in_group("doors").size() == 8,"Six exploration doors and two locked exits")
	var spawn := PhysicsShapeQueryParameters3D.new()
	spawn.shape = player.shape
	spawn.transform = player.collider.global_transform
	spawn.collision_mask = 1
	check(main.get_world_3d().direct_space_state.intersect_shape(spawn).is_empty(),"Spawn capsule is clear")
	main.resume()
	player.position = Vector3(0,0.1,0)
	player.camera.look_at(Vector3(-2,1.2,0))
	await frames(3)
	var interaction: Node
	for child in main.get_children():
		if child.get_script() == load("res://scripts/interaction.gd"):
			interaction = child
	check(is_instance_valid(interaction.target) and "Security" in interaction.prompt_label.text,"Raycast provides nearby contextual door prompt")
	var use := InputEventKey.new()
	use.physical_keycode = KEY_E
	use.pressed = true
	Input.parse_input_event(use)
	Input.flush_buffered_events()
	await process_frame
	await frames(3)
	use.pressed = false
	Input.parse_input_event(use)
	Input.flush_buffered_events()
	var security_door = main.hospital.get_node("InteractiveDoors/Securityoffice")
	check(absf(security_door.target_angle)>0.1,"E interaction action opens targeted door")
	security_door.reset()
	player.position = Vector3(0,0.1,8)
	player.camera.rotation = Vector3.ZERO
	await frames(3)
	check(not is_instance_valid(interaction.target),"No interaction target outside range")
	for pair in [[Vector3(0,1,11),Vector3(0,1,13)],[Vector3(0,1,-25),Vector3(0,1,-27)],[Vector3(-8,1,0),Vector3(-10,1,0)],[Vector3(8,1,0),Vector3(10,1,0)]]:
		check(not ray(pair[0],pair[1]).is_empty(),"Hospital boundary collision "+str(pair[1]))
	for d in get_nodes_in_group("doors"):
		var from: Vector3 = d.global_transform * Vector3(0.75,1.1,1)
		var to: Vector3 = d.global_transform * Vector3(0.75,1.1,-1)
		check(not ray(from,to).is_empty(),d.display_name+" closed collision")
		var response: String = d.interact()
		if d.locked:
			check(not response.is_empty() and d.target_angle == 0,d.display_name+" stays locked")
	main.resume()
	await frames(90)
	for d in get_nodes_in_group("doors"):
		if d.locked:
			continue
		check(absf(d.leaf.rotation.y-deg_to_rad(d.open_angle)) < 0.01,d.display_name+" fully opens")
		var from: Vector3 = d.global_transform * Vector3(0.75,1.1,0.8)
		var to: Vector3 = d.global_transform * Vector3(0.75,1.1,-0.8)
		check(ray(from,to).is_empty(),d.display_name+" open passage clear")
	# Actual controller input verifies movement, sprint, crouch and battery.
	var initial: Vector3 = player.position
	var initial_battery: float = player.battery
	Input.action_press("forward")
	Input.action_press("sprint")
	await frames(35)
	Input.action_release("forward")
	Input.action_release("sprint")
	check(player.position.z < initial.z-1.0 and player.stamina < 99,"Movement and sprint consume stamina")
	check(player.battery < initial_battery,"Flashlight drains battery")
	Input.action_press("crouch")
	await frames(3)
	check(player.shape.height < 1.1,"Crouch changes capsule")
	Input.action_release("crouch")
	await frames(3)
	check(player.shape.height > 1.6,"Standing clearance returns capsule")
	main.set_simulation(false)
	var held_battery: float = player.battery
	await frames(5)
	check(is_equal_approx(held_battery,player.battery),"Pause freezes battery")
	# Sweep capsule through corridor and each room's central approach.
	player.active = false
	var routes := [Vector3(0,0.05,6),Vector3(0,0.05,0),Vector3(-5.5,0.05,0),Vector3(0,0.05,0),Vector3(5.5,0.05,0),Vector3(0,0.05,0),Vector3(0,0.05,-9),Vector3(-5.5,0.05,-9),Vector3(0,0.05,-9),Vector3(5.5,0.05,-9),Vector3(0,0.05,-9),Vector3(0,0.05,-19),Vector3(-5.5,0.05,-19),Vector3(0,0.05,-19),Vector3(5.5,0.05,-19),Vector3(0,0.05,-19),Vector3(0,0.05,-25)]
	player.position = routes[0]
	for destination in routes.slice(1):
		var start: Vector3 = player.position
		var steps := int(ceilf(start.distance_to(destination)/0.15))
		var clear := true
		for i in range(1,steps+1):
			var point := start.lerp(destination,float(i)/steps)
			spawn.transform = Transform3D(Basis.IDENTITY,point+Vector3.UP*0.85)
			if not main.get_world_3d().direct_space_state.intersect_shape(spawn,1).is_empty():
				clear = false
				print("Obstructed at ",point)
				break
		check(clear,"Capsule route to "+str(destination))
		player.position = destination
		await frames(1)
	# Closing leaf must stop before touching a player occupying its doorway.
	var sample = get_nodes_in_group("doors")[0]

	# Door ordering is security first after main entrance, so choose explicitly.
	for d in get_nodes_in_group("doors"):
		if not d.locked:
			sample = d
			break
	player.position = sample.global_transform * Vector3(0.75,0.05,0)
	player.velocity = Vector3.ZERO
	await frames(2)
	sample.paused = false
	sample.interact()
	await frames(90)
	check(absf(sample.leaf.rotation.y)>0.15,"Door stops closing before player capsule")
	player.position = Vector3(0,0.1,8)
	await frames(90)
	check(absf(sample.leaf.rotation.y)<0.01,"Door resumes closing when clear")
	main.restart()
	check(player.position.is_equal_approx(main.hospital.get_node("PlayerSpawn").position),"Restart restores spawn")
	print("PHASE 2 TEST FAILURES: ",failures)
	quit(1 if failures else 0)
