extends SceneTree
var failures := 0
var checks := 0
var main: Node
var game: Node
var enemy: Node
func _initialize() -> void:
	call_deferred("run")
	create_timer(100).timeout.connect(func(): push_error("Phase 4 timeout"); quit(2))
func check(value: bool, title: String) -> void:
	checks += 1
	if value:
		print("PASS: ",title)
	else:
		failures += 1
		push_error("FAIL: "+title)
func frames(count: int = 2) -> void:
	for i in range(count):
		await physics_frame
func run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await frames(5)
	game = main.session
	enemy = game.enemy
	for i in range(120):
		if game.navigation.synchronized:
			break
		await physics_frame
	var player = main.player
	main.resume()
	check(enemy.state == "Dormant" and not enemy.model.visible,"Enemy dormant at start")
	check(game.navigation.polygon_total>0,"Hospital navigation polygons baked")
	check(not enemy.debug_enabled,"Development debug is off normally")
	var map: RID = main.get_world_3d().navigation_map
	for point in enemy.patrol_points:
		var path := NavigationServer3D.map_get_path(map,Vector3(0,0.1,-12),point,true)
		check(path.size()>1 and path[path.size()-1].distance_to(point)<1,"Navigation reaches patrol destination "+str(point))
	var Noise = load("res://scripts/enemy/noise.gd")
	check(Noise.foot_intensity(true,false)<Noise.foot_intensity(false,false) and Noise.foot_intensity(false,false)<Noise.foot_intensity(false,true),"Crouch/walk/sprint noise ordered")
	# Geometric sight uses actual occluding room wall and closed door.
	enemy.position = Vector3(0,0.05,-9)
	enemy.rotation.y = -PI/2
	player.position = Vector3(5,0.05,-11)
	await frames()
	check(not enemy.can_see_player(),"Vision cannot pass through ward wall")
	player.position = Vector3(0,0.05,-14)
	enemy.rotation.y = 0
	await frames()
	check(enemy.can_see_player(),"Visible corridor player passes vision sensor")
	player.hidden = true
	check(not enemy.can_see_player(),"Proper hiding removes visual detection")
	player.hidden = false
	for item in game.objects:
		if item.item_id == "access_card":
			item.interact()
	check(game.inventory.count("access_card")==0,"Director card requires the classified handover, preserving enemy introduction")
	game.collect("experiment")
	check(enemy.state == "Idle" and enemy.model.visible and game.flags.get("enemy_introduced",false),"Classified record introduces The Patient")
	# Hearing records the event position, not the player's present position.
	enemy.grace = 0
	player.position = Vector3(-5.5,0.05,0)
	enemy.position = Vector3(0,0.05,-12)
	enemy.change_state("Patrol")
	var sound := Vector3(0,0.05,-16)
	game.noise.emit_noise(sound,12,"sprint")
	check(enemy.state == "Suspicious" and enemy.last_known.is_equal_approx(sound),"Hearing investigates emitted position")
	await frames(45)
	check(enemy.state in ["Investigate","Search"],"Suspicion transitions into investigation")
	# Physical navigation visits every accessible room from the corridor.
	game.inventory.add("security_key")
	game.get_door("Securityoffice").interact()
	game.submit_code("0317")
	player.position = Vector3(0,0.05,10)
	player.flashlight_on = false
	player.hidden = true
	enemy.patrol_speed = 6
	enemy.search_duration = 1.0
	for destination in [Vector3(-4,0,0),Vector3(5.4,0,0),Vector3(-5.3,0,-9),Vector3(5.4,0,-9),Vector3(-5.3,0,-19),Vector3(5.4,0,-19)]:
		enemy.change_state("Investigate")
		enemy.last_known = destination
		enemy.set_destination(destination)
		var reached := false
		for i in range(500):
			await physics_frame
			if Vector2(enemy.position.x-destination.x,enemy.position.z-destination.z).length()<0.8:
				reached = true
				break
		check(reached,"Physical agent route reaches room "+str(destination))
		# Return physically to corridor so each route exercises doorway handling.
		enemy.last_known = Vector3(0,0,destination.z)
		enemy.change_state("Investigate")
		enemy.set_destination(enemy.last_known)
		for i in range(300):
			await physics_frame
			if absf(enemy.position.x)<0.6:
				break
	# Search duration is bounded and yields to a return/patrol state.
	enemy.last_known = enemy.position
	enemy.change_state("Search")
	await frames(80)
	check("Return" in enemy.history,"Search eventually returns to patrol")
	# Actual sight builds gradually into a chase.
	player.hidden = false
	player.position = Vector3(0,0.05,-10)
	player.flashlight_on = true
	enemy.position = Vector3(0,0.05,-15)
	enemy.rotation.y = PI
	enemy.patrol_speed = 0
	enemy.change_state("Idle")
	enemy.grace = 0
	enemy.detection = 0
	await frames(3)
	check(enemy.detection<1,"Detection builds rather than snapping instantly")
	Input.action_press("crouch")
	enemy.detection = 0
	await frames(25)
	var crouched_detection: float = enemy.detection
	Input.action_release("crouch")
	await frames(2)
	enemy.detection = 0
	await frames(25)
	check(enemy.detection>crouched_detection,"Actual crouch input slows visual detection buildup")
	await frames(150)
	check("Chase" in enemy.history,"Visible player triggers chase")
	# Break visual contact by moving behind a solid wall.
	player.position = Vector3(-5.5,0.05,-19)
	enemy.position = Vector3(0,0.05,-9)
	enemy.last_known = Vector3(0,0,-12)
	enemy.change_state("Chase")
	enemy.visible_player = false
	enemy.lost_time = 0
	await frames(110)
	check(enemy.state in ["Search","Return","Patrol","Idle"],"Lost sight becomes bounded search")
	# Locker and real under-bed volume both support entry and unobstructed exit.
	enemy.paused = true
	enemy.position = Vector3(0,0.05,-24)
	for spot in [game.hiding.spots[0],game.hiding.spots[4],game.hiding.spots[5]]:
		player.position = spot.approach_position()
		game.hiding.toggle(spot)
		await frames(36)
		check(player.hidden and game.hiding.current==spot,"Hide in "+spot.label)
		check(not enemy.can_see_player(),"Enemy cannot see concealed "+spot.label)
		game.hiding.exit()
		await frames(36)
		check(not player.hidden and game.hiding.current==null,"Leave "+spot.label+" safely")
	# Directly observed entry retains only the observed hiding location.
	var locker = game.hiding.spots[0]
	player.position = locker.approach_position()
	enemy.position = player.position+Vector3(0.8,0,0)
	enemy.rotation.y = 0
	game.hiding.toggle(locker)
	await frames(36)
	check(enemy.witnessed_spot==locker,"Observed entry remembers hiding location")
	enemy.last_known = locker.approach_position()
	enemy.change_state("Chase")
	enemy.paused = false
	await frames(60)
	check(not player.hidden and game.hiding.current==null,"Enemy exposes a directly witnessed hiding place")
	enemy.paused = true
	# Attack tests check occlusion, range and real cooldown damage timing.
	player.position = Vector3(0,0.05,-12)
	enemy.position = Vector3(0,0.05,-13)
	enemy.rotation.y = PI
	player.health = 100
	player.damage_recovery = 0
	enemy.cooldown = 0
	enemy.last_known = player.position
	enemy.change_state("Attack")
	enemy.paused = false
	await frames(32)
	check(player.health==68,"Attack deals configured damage after windup")
	await frames(45)
	check(player.health==68,"Attack cooldown prevents continuous damage")
	enemy.paused = true
	player.position = Vector3(5.5,0.05,-11)
	enemy.position = Vector3(0,0.05,-9)
	check(not enemy.can_attack(),"Attack cannot pass through walls or exceed range")
	var blocked_door = game.get_door("Patient101")
	blocked_door.reset()
	blocked_door.locked = true
	enemy.position = Vector3(-1.5,0.05,-9)
	player.position = Vector3(-2.5,0.05,-9)
	await frames(2)
	check(not enemy.can_attack(),"Nearby closed door blocks attack line of sight")
	player.position = Vector3(0,0.05,8)
	player.hidden = true
	enemy.history.clear()
	enemy.patrol_speed = 3
	enemy.velocity = Vector3.ZERO
	enemy.visible_player = false
	enemy.sensor_time = 0
	enemy.stuck_time = 0
	enemy.door_wait_time = 0
	enemy.position = Vector3(-1,0.05,-9)
	enemy.last_known = Vector3(-5.3,0,-9)
	enemy.change_state("Investigate")
	enemy.set_destination(enemy.last_known)
	enemy.paused = false
	await frames(90)
	check(enemy.position.x>-1.8 and enemy.position.x<-1.25,"Physical movement reaches but cannot bypass a locked door")
	await frames(170)
	check("Return" in enemy.history,"Blocked navigation recovers without teleportation")
	enemy.paused = true
	player.hidden = false
	blocked_door.locked = false
	game.inventory.add("medkit")
	check(game.inventory.use("medkit",player) and player.health==100,"Medical kit heals enemy damage")
	player.damage_recovery = 0
	player.take_damage(100)
	check(game.ended and game.ui.mode=="outcome","Death stops game and opens death screen")
	main.restart()
	await frames()
	check(enemy.state=="Dormant" and not player.hidden and player.health==100,"Restart resets enemy, hiding and health")
	# A legal powered/card-authorized exit still completes with the enemy live.
	game.collect("experiment")
	game.collect("access_card")
	game.collect("fuse")
	game.operate_power()
	game.operate_power()
	game.authorize_exit()
	game.get_door("Emergencyexit").interact()
	enemy.grace = 0
	await frames(100)
	check(enemy.state!="Dormant" and game.flags.get("exit_authorized",false),"Enemy remains live while exit puzzle is solved")
	player.position = Vector3(0,0.05,-24.7)
	player.rotation = Vector3.ZERO
	player.camera.rotation = Vector3.ZERO
	Input.action_press("forward")
	await frames(65)
	Input.action_release("forward")
	check(game.ended and player.health>0 and player.position.z < -26.6,"Player can cross the authorized exit with an active enemy")
	print("PHASE 4: ",checks," checks; failures=",failures)
	quit(1 if failures else 0)
