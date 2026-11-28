extends SceneTree
var failures := 0
var checks := 0
var main: Node
var game: Node
func _initialize() -> void:
	call_deferred("run")
	create_timer(45).timeout.connect(func(): push_error("Phase 3 test timeout"); quit(2))
func check(value: bool, title: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error("FAIL: "+title)
	else:
		print("PASS: ",title)
func frames(count: int = 2) -> void:
	for i in range(count):
		await physics_frame
func object(id: String) -> Node:
	for item in game.objects:
		if item.item_id == id and not item.taken:
			return item
	return null
func take(id: String) -> void:
	var item = object(id)
	if item.kind in ["drawer","cabinet"]:
		item.interact()
		check(item.opened,"Container opens for "+id)
	item.interact()
	check(game.inventory.count(id)>0,"Collected "+id)
	var before: int = game.inventory.count(id)
	item.interact()
	check(game.inventory.count(id)==before,"Repeated use cannot duplicate "+id)
	if not game.ui.mode.is_empty():
		game.ui.close()
func run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await frames(3)
	game = main.session
	main.resume()
	# Every interactable must have a clear, capsule-sized approach and ray target.
	for item in game.objects:
		var reachable := false
		for i in range(32):
			var angle := i*TAU/16
			var feet: Vector3 = item.global_position+Vector3(cos(angle),0,sin(angle))*(1.0 if i<16 else 1.65)
			feet.y = 0.05
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = main.player.shape
			query.transform = Transform3D(Basis.IDENTITY,feet+Vector3.UP*0.85)
			query.collision_mask = 1
			if not main.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
				continue
			var eye := feet+Vector3.UP*1.57
			var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye,item.global_position,1))
			if hit.get("collider") == item and eye.distance_to(item.global_position)<2.6:
				reachable = true
				break
		check(reachable,"Clear in-range ray approach: "+item.display_name)
	check(game.objective().begins_with("Find a way out"),"Initial objective")
	game.get_door("Mainentrance").interact()
	check(game.flags.get("entrance_checked",false),"Main entrance advances investigation")
	check(not game.get_door("Securityoffice").interact().is_empty(),"Security requires its actual key")
	check(not game.operate_power().is_empty() and not game.flags.get("power",false),"Power cannot restore without fuse")
	check(not game.authorize_exit().is_empty() and not game.flags.get("exit_authorized",false),"Exit blocked without power/card")
	take("evacuation")
	take("security_key")
	game.get_door("Securityoffice").interact()
	check(not game.get_door("Securityoffice").locked,"Collected key unlocks security automatically")
	check(game.inventory.count("security_key")==1,"Quest key retained")
	take("incident")
	check(game.flags.get("shutdown_known",false),"Shutdown discovered through incident record")
	take("restricted")
	take("admission")
	check(not game.submit_code("9999") and game.get_door("Patient103").locked,"Incorrect code rejected")
	game.ui.keypad()
	game.ui.code_entry.text = "0000"
	game.ui.submit_code()
	check("DENIED" in game.ui.keypad_status.text,"Keypad gives incorrect-code feedback")
	game.ui.code_entry.text = "0317"
	game.ui.submit_code()
	check("GRANTED" in game.ui.keypad_status.text and not game.get_door("Patient103").locked,"Clued transfer time unlocks ward")
	game.ui.close()
	take("experiment")
	take("access_card")
	take("director")
	take("nurse")
	take("maintenance")
	check(game.inventory.documents_found()==8,"All eight original records collectible")
	game.ui.inventory()
	check(game.ui.mode == "inventory" and not main.player.active,"Inventory modal freezes movement")
	game.ui.select_item("admission")
	check(game.ui.mode == "document","Collected record reopens from inventory")
	game.ui.close()
	take("battery")
	main.player.battery = 12
	check(game.inventory.use("battery",main.player) and main.player.battery==100,"Battery replacement restores full charge")
	take("medkit")
	check(main.player.take_damage(60) and main.player.health==40,"Damage interface applies health loss")
	check(not main.player.take_damage(10),"Damage grants brief recovery")
	check(game.inventory.use("medkit",main.player) and main.player.health==85,"Medical kit heals and consumes")
	take("fuse")
	game.operate_power()
	check(game.flags.get("fuse_inserted",false) and not game.flags.get("power",false),"Fuse inserted separately from power activation")
	check(game.inventory.count("fuse")==0,"Installed fuse consumed once")
	game.operate_power()
	check(game.flags.get("power",false) and game.power_lights[0].visible,"Power changes lights")
	game.authorize_exit()
	check(game.flags.get("exit_authorized",false) and not game.get_door("Emergencyexit").locked,"Power and card release exit")
	var exit_door = game.get_door("Emergencyexit")
	exit_door.interact()
	await frames(90)
	var player = main.player
	player.position = Vector3(0,0.05,-24.7)
	player.rotation = Vector3.ZERO
	player.camera.rotation = Vector3.ZERO
	Input.action_press("forward")
	await frames(60)
	Input.action_release("forward")
	check(player.position.z < -26.6 and game.ended,"Actual controller crosses exit and completes session")
	check(game.ui.mode == "outcome","Completion screen appears")
	main.restart()
	check(not game.ended and game.inventory.contents.is_empty() and not game.flags.get("power",false),"Restart clears progression and inventory")
	check(main.player.health==100 and game.get_door("Securityoffice").locked,"Restart restores health and locks")
	var restored := true
	for item in game.objects:
		restored = restored and not item.taken and item.visible
	check(restored,"Restart restores all collectibles")
	print("PHASE 3: ",checks," checks; failures=",failures)
	quit(1 if failures else 0)
