extends Node
## Opt-in diagnostics compiled into the separate Web Test preset only.
## Production Web has no web_test feature and never instantiates this node.
var main: Node
var callback: JavaScriptObject
var commands: Array[Dictionary] = []
var last_id := 0
var error := ""
var interaction: Node
var path_count := 0
var horror_accepted := false
func _ready() -> void:
	if not OS.has_feature("web_test"):
		queue_free()
		return
	for child in main.get_children():
		if child.get_script() == load("res://scripts/interaction.gd"):
			interaction = child
	callback = JavaScriptBridge.create_callback(receive)
	JavaScriptBridge.get_interface("window").midnightProbeCommand = callback
func receive(args: Array) -> void:
	if args.size()>0:
		var parsed = JSON.parse_string(str(args[0]))
		if parsed is Dictionary:
			commands.append(parsed)
func _physics_process(_delta: float) -> void:
	for command in commands:
		error = ""
		run_command(command)
		last_id = int(command.get("id",0))
	commands.clear()
func _process(_delta: float) -> void:
	var game = main.session
	var player = main.player
	var target: Node = interaction.target
	var buttons: Array[Dictionary] = []
	for parent in [main.menu,game.ui.panel]:
		for button in parent.find_children("*","Button",true,false):
			if button.is_visible_in_tree():
				var rect: Rect2 = button.get_global_rect()
				buttons.append({"text":button.text,"x":rect.position.x,"y":rect.position.y,"width":rect.size.x,"height":rect.size.y})
	var result := {"last_id":last_id,"error":error,"started":main.started,"active":player.active,"ended":game.ended,"ui_mode":game.ui.mode,"health":player.health,"battery":player.battery,"hidden":player.hidden,"hiding_transition":game.hiding.transitioning,"physics_frame":Engine.get_physics_frames(),"position":[player.position.x,player.position.y,player.position.z],"flags":game.flags,"inventory":game.inventory.contents,"documents":game.inventory.documents_found(),"buttons":buttons,"target_id":str(target.get("item_id")) if is_instance_valid(target) else "","target_name":str(target.get("display_name")) if is_instance_valid(target) else "","target_opened":false,"enemy_state":game.enemy.state,"enemy_position":[game.enemy.position.x,game.enemy.position.y,game.enemy.position.z],"enemy_detection":game.enemy.detection,"enemy_can_see":game.enemy.can_see_player(),"nav_ready":game.navigation.synchronized,"nav_polygons":game.navigation.polygon_total,"keypad_status":game.ui.keypad_status.text if is_instance_valid(game.ui.keypad_status) else ""}
	if is_instance_valid(target) and target.get_script() == load("res://scripts/gameplay/world_interactable.gd"):
		result.target_opened = target.opened
	result.horror_count = game.director.event_count
	result.horror_accepted = horror_accepted
	result.horror_time = game.director.time
	result.audio_muted = AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambience"))
	result.audio_pool = game.feedback.voices.size()
	result.flashlight_on = player.flashlight_on
	result.stamina = player.stamina
	result.crouched = player.crouched
	result.yaw = player.rotation.y
	result.path_count = path_count
	result.shadows_enabled = player.flashlight.shadow_enabled
	result.fog_enabled = main.hospital.get_node("HospitalAtmosphere").environment.fog_enabled
	result.powered_lights = 0
	for light in game.power_lights:
		if light.visible:
			result.powered_lights += 1
	result.doors = {}
	for door in get_tree().get_nodes_in_group("doors"):
		result.doors[door.name] = {"locked":door.locked,"angle":door.leaf.rotation.y}
	if is_instance_valid(game.ui.code_entry):
		var rect: Rect2 = game.ui.code_entry.get_global_rect()
		result.code_entry = {"x":rect.position.x,"y":rect.position.y,"width":rect.size.x,"height":rect.size.y}
	JavaScriptBridge.get_interface("window").midnightProbeSnapshot = JSON.stringify(result)
func resume_for_fixture() -> void:
	if not main.session.ui.mode.is_empty():
		main.session.ui.close()
	main.resume()
	main.player.velocity = Vector3.ZERO
func run_command(command: Dictionary) -> void:
	var game = main.session
	var player = main.player
	match str(command.get("action","")):
		"horror_event":
			game.director.enabled=false
			game.director.since_event=100
			horror_accepted=game.director.trigger(str(command.get("event","broken_announcement")))
		"audio_volume":
			game.feedback.set_volume("Ambience",float(command.get("value",0.7)))
		"navigation":
			path_count = 0
			for point in game.enemy.patrol_points:
				var route := NavigationServer3D.map_get_path(main.get_world_3d().navigation_map,Vector3(0,0,-12),point,true)
				if route.size()>1 and route[route.size()-1].distance_to(point)<1:
					path_count += 1
		"approach":
			resume_for_fixture()
			var id := str(command.get("item",""))
			for item in game.objects:
				if item.item_id == id and not item.taken and (not command.has("kind") or item.kind == command.kind):
					if aim_at_item(item):
						return
			error = "No clear approach for "+id
		"door":
			resume_for_fixture()
			var door: Node3D = game.get_door(str(command.door))
			var center: Vector3 = door.global_transform*Vector3(0.75,1.1,0)
			player.position = Vector3(door.position.x-signf(door.position.x)*1.2,0.05,center.z)
			player.rotation = Vector3.ZERO
			player.camera.look_at(center)
		"hiding":
			resume_for_fixture()
			var spot: Node3D = game.hiding.spots[int(command.get("spot",0))]
			player.position = spot.approach_position()
			player.rotation = Vector3.ZERO
			player.camera.look_at(spot.global_position+Vector3(spot.approach.x*0.65,0.32,0) if spot.eye_height<0.5 else spot.global_transform*Vector3(0,1.1,0.44))
		"drain":
			player.battery = 5
		"damage":
			player.damage_recovery = 0
			player.take_damage(float(command.get("amount",45)))
		"enemy_chase":
			resume_for_fixture()
			player.position = Vector3(0,0.05,-10)
			player.rotation = Vector3.ZERO
			player.camera.rotation = Vector3.ZERO
			player.flashlight_on = true
			game.enemy.position = Vector3(0,0.05,-15)
			game.enemy.rotation.y = PI
			game.enemy.grace = 0
			game.enemy.detection = 0
			game.enemy.sensor_time = 0
			game.enemy.patrol_speed = 0
			game.enemy.change_state("Idle")
		"break_sight":
			player.position = Vector3(5.5,0.05,-11)
			player.velocity = Vector3.ZERO
		"enemy_attack":
			resume_for_fixture()
			player.position = Vector3(0,0.05,-12)
			player.health = 100
			player.damage_recovery = 0
			game.enemy.position = Vector3(0,0.05,-13)
			game.enemy.rotation.y = PI
			game.enemy.last_known = player.position
			game.enemy.cooldown = 0
			game.enemy.change_state("Idle")
			game.enemy.change_state("Attack")
		"park_enemy":
			game.enemy.position = Vector3(0,0.05,-23)
			game.enemy.velocity = Vector3.ZERO
			game.enemy.patrol_speed = 0
			game.enemy.grace = 1000
			game.enemy.change_state("Idle")
		"exit_approach":
			resume_for_fixture()
			player.position = Vector3(0,0.05,-24.7)
			player.rotation = Vector3.ZERO
			player.camera.look_at(Vector3(0,1.1,-25.83))
		"snapshot":
			pass
		_:
			error = "Unknown diagnostic command"
func aim_at_item(item: Node3D) -> bool:
	for i in range(48):
		var angle := i*TAU/16
		var feet: Vector3 = item.global_position+Vector3(cos(angle),0,sin(angle))*(0.85+float(i/16)*0.35)
		feet.y = 0.05
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = main.player.shape
		query.transform = Transform3D(Basis.IDENTITY,feet+Vector3.UP*0.85)
		query.collision_mask = 1
		if not main.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			continue
		var eye := feet+Vector3.UP*1.57
		var ray := PhysicsRayQueryParameters3D.create(eye,item.global_position,1)
		var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.get("collider") == item and eye.distance_to(item.global_position)<2.6:
			main.player.position = feet
			main.player.rotation = Vector3.ZERO
			main.player.camera.rotation = Vector3.ZERO
			main.player.camera.look_at(item.global_position)
			return true
	return false
