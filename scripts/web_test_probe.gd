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
var checkpoint_accepted := false
var benchmark_camera := false
var benchmark_yaw := 0.0
var benchmark_pitch := 0.0
var benchmark_rotation := Vector3.ZERO
var saved_inventory: Dictionary={}
var ending_presentations: Array[Dictionary]=[]
var settings_gain := -1.0
func _ready() -> void:
	if not OS.has_feature("web_test"):
		queue_free()
		return
	for child in main.get_children():
		if child.get_script() == load("res://scripts/interaction.gd"):
			interaction = child
	var settings := ConfigFile.new()
	if preload("res://scripts/platform/persistent_store.gd").load_config(settings,"user://settings.cfg")==OK: settings_gain=float(settings.get_value("audio","Ambience",-1.0))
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
	for parent in [main.menu,game.ui.panel,main.mvp.interface.opening]:
		for button in parent.find_children("*","Button",true,false):
			if button.is_visible_in_tree():
				var rect: Rect2 = button.get_global_rect()
				var clip: Rect2=main.get_viewport().get_visible_rect()
				var ancestor=button.get_parent()
				while ancestor:
					if ancestor is ScrollContainer: clip=clip.intersection(ancestor.get_global_rect())
					ancestor=ancestor.get_parent()
				buttons.append({"text":button.text,"x":rect.position.x,"y":rect.position.y,"width":rect.size.x,"height":rect.size.y,"clip":{"x":clip.position.x,"y":clip.position.y,"width":clip.size.x,"height":clip.size.y}})
	var campaign_state = Campaign.state if Campaign else {}
	var navigation_guide = main.navigation_guide
	var result := {"last_id":last_id,"error":error,"started":main.started,"active":player.active,"ended":game.ended,"ui_mode":game.ui.mode,"health":player.health,"battery":player.battery,"hidden":player.hidden,"hiding_transition":game.hiding.transitioning,"physics_frame":Engine.get_physics_frames(),"position":[player.position.x,player.position.y,player.position.z],"flags":game.flags,"inventory":game.inventory.contents,"documents":game.inventory.documents_found(),"buttons":buttons,"target_id":str(target.get("item_id")) if is_instance_valid(target) else "","target_name":str(target.get("display_name")) if is_instance_valid(target) else "","target_opened":false,"enemy_state":game.enemy.state,"enemy_position":[game.enemy.position.x,game.enemy.position.y,game.enemy.position.z],"enemy_detection":game.enemy.detection,"enemy_can_see":game.enemy.can_see_player(),"nav_ready":game.navigation.synchronized,"nav_polygons":game.navigation.polygon_total,"keypad_status":game.ui.keypad_status.text if is_instance_valid(game.ui.keypad_status) else "","campaign_mode":str(Campaign.mode if Campaign else ""),"campaign_current":int(campaign_state.get("current",0))}
	if is_instance_valid(target) and target.get_script() == load("res://scripts/gameplay/world_interactable.gd"):
		result.target_opened = target.opened
	result.viewport=[main.get_viewport().get_visible_rect().size.x,main.get_viewport().get_visible_rect().size.y]
	result.chapter_id=int(main.get_meta("chapter_id",1))
	result.opening_caption=main.mvp.interface.opening_caption.text if is_instance_valid(main.mvp.interface.opening_caption) else ""
	result.objective_text=main.hud.text if is_instance_valid(main.hud) else ""
	if is_instance_valid(navigation_guide):
		result.guide_route_enabled=navigation_guide.route_enabled
		result.guide_route_requested=navigation_guide.route_requested
		result.guide_route_visible=navigation_guide.route_root.visible
		result.guide_route_points=navigation_guide.route_points.size()
		result.guide_marker_visible=navigation_guide.destination_label.visible
		result.guide_map_open=navigation_guide.map_open
		result.guide_map_rooms=navigation_guide.map_rooms.size()
		result.guide_map_doors=navigation_guide.map_doors.size()
		result.guide_target_id=navigation_guide.current_target_id
	var journal_menu=main.find_child("JournalMenu",true,false)
	result.journal_visible=journal_menu.is_visible if is_instance_valid(journal_menu) else false
	result.journal_documents=game.journal.get_discovered_count() if is_instance_valid(game.journal) else 0
	if is_instance_valid(journal_menu) and is_instance_valid(journal_menu.panel) and journal_menu.is_visible:
		var journal_rect: Rect2=journal_menu.panel.get_global_rect()
		result.journal_rect={"x":journal_rect.position.x,"y":journal_rect.position.y,"width":journal_rect.size.x,"height":journal_rect.size.y}
	var ghost=game.get_node_or_null("HollowNurse")
	result.ghost_present=is_instance_valid(ghost)
	result.ghost_visible=ghost.is_visible if is_instance_valid(ghost) else false
	result.ghost_manifestations=ghost.manifestations if is_instance_valid(ghost) else 0
	result.ghost_alpha=ghost.model.get_child(0).material_ghost.albedo_color.a if is_instance_valid(ghost) and is_instance_valid(ghost.model) and ghost.model.get_child_count()>0 else 0.0
	result.ending_presentations=ending_presentations
	result.intro_active=main.mvp.intro_active
	result.menu_page=main.mvp.interface.page
	result.difficulty=main.mvp.difficulty
	result.quality=main.mvp.quality
	result.invert_y=main.mvp.invert_y
	result.subtitles=main.mvp.subtitles
	result.checkpoint=main.mvp.saves.available()
	result.saved_inventory=saved_inventory
	result.checkpoint_accepted=checkpoint_accepted
	result.save_error=main.mvp.saves.error
	result.persistent=main.mvp.saves.persistent
	result.frames_drawn=Engine.get_frames_drawn()
	result.cpu_process_ms=Performance.get_monitor(Performance.TIME_PROCESS)*1000
	result.audio_cache_entries=game.feedback.cache.size()
	result.room_culling=main.mvp.visibility.enabled
	result.draw_calls=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	result.batch_sources=main.mvp.batches.source_count
	result.batch_count=main.mvp.batches.batches.size()
	result.render_scale=main.get_viewport().scaling_3d_scale
	result.stats=main.mvp.stats
	result.horror_count = game.director.event_count
	result.horror_accepted = horror_accepted
	result.horror_time = game.director.time
	result.settings_gain=settings_gain
	result.ambience_gain=game.feedback.volumes.Ambience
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
		"benchmark_camera":
			benchmark_camera=bool(command.get("enabled",false))
			benchmark_yaw=player.rotation.y; benchmark_pitch=player.camera.rotation.x; benchmark_rotation=player.camera.rotation
		"benchmark_view":
			resume_for_fixture()
			var view: String=str(command.get("view","corridor"))
			player.position=Vector3(0,0.05,8) if view=="reception" else (Vector3(-4.45,0.05,-11) if view=="patient" else Vector3(0,0.05,-10))
			player.rotation=Vector3.ZERO; player.camera.rotation=Vector3.ZERO
			if view=="patient":
				for item in game.objects:
					if item.item_id=="admission": player.camera.look_at(item.global_position); break
			benchmark_yaw=0; benchmark_pitch=player.camera.rotation.x; benchmark_rotation=player.camera.rotation; benchmark_camera=true
		"save_checkpoint":
			checkpoint_accepted=main.mvp.saves.write_checkpoint()
			saved_inventory=main.mvp.saves.read_checkpoint().get("inventory",{})
		"storage_failure":
			main.mvp.saves.simulate_failure=bool(command.get("value",false))
		"quality":
			var quality: String=str(command.get("value","Medium"))
			if quality in ["Low","Medium","High"]:
				main.mvp.quality=quality; main.mvp.save_preferences()
		"surface_normals":
			for material in main.mvp.normal_defaults: material.normal_enabled=main.mvp.normal_defaults[material] and bool(command.get("value",true))
		"batching":
			main.mvp.batches.set_enabled(bool(command.get("value",true)))
		"horror_event":
			game.director.enabled=false
			game.director.since_event=100
			horror_accepted=game.director.trigger(str(command.get("event","broken_announcement")))
		"audio_volume":
			game.feedback.set_volume("Ambience",float(command.get("value",0.7)))
			if command.get("persist",false):
				main.save_settings()
				var settings := ConfigFile.new()
				if settings.load("user://settings.cfg")==OK: settings_gain=float(settings.get_value("audio","Ambience",-1.0))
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
		"campaign_new":
			if Campaign and Campaign.mode != "campaign":
				var difficulty: String = str(command.get("difficulty","Normal"))
				Campaign.new_campaign(difficulty)
		"campaign_continue":
			if Campaign:
				Campaign.continue_campaign()
		"campaign_load_chapter":
			if Campaign:
				var chapter: int = int(command.get("chapter",1))
				Campaign.load_chapter(chapter,"new")
		"campaign_unlock_all":
			if Campaign:
				if Campaign.state.is_empty(): Campaign.state=Campaign.storage.fresh("Normal")
				Campaign.mode="campaign"
				Campaign.state.unlocked=[1,2,3,4,5]
				Campaign.state.current=1
				Campaign.storage.save(Campaign.state)
		"campaign_ending_screens":
			ending_presentations.clear()
			Campaign.game = main
			var endings=[
				{"research":"expose","evacuation":"route","name":"Disclosure"},
				{"research":"expose","evacuation":"contain","name":"Containment"},
				{"research":"destroy","evacuation":"leave","name":"Quiet escape"},
				{"research":"expose","evacuation":"leave","name":"Unanswered truth"}
			]
			for ending in endings:
				Campaign.mode="campaign"
				Campaign.state=Campaign.storage.fresh("Story")
				Campaign.state.unlocked=[1,2,3,4,5]
				Campaign.state.current=5
				Campaign.state.decisions={"research":ending.research,"evacuation":ending.evacuation}
				var resolved: String=game.resolve_ending(ending.research,ending.evacuation)
				game.ending_id=resolved
				Campaign.complete_chapter()
				var presentation: String=game.ui.column.get_child(0).text
				ending_presentations.append({"expected":ending.name,"resolved":resolved,"shown":resolved==ending.name and presentation.contains(resolved.to_upper()),"page":game.ui.mode})
		"ghost_manifest":
			var ghost=game.get_node_or_null("HollowNurse")
			if is_instance_valid(ghost):
				ghost.reset_generation += 1
				var target=player.global_position-player.camera.global_transform.basis.z*4.5
				target.y=player.global_position.y
				ghost.look_at(player.global_position+Vector3.UP)
				ghost.manifest_encounter({"type":"web_visual_fixture","location":target,"duration":8.0})
			else:
				error="Hollow Nurse node is unavailable"
		"end_chapter":
			resume_for_fixture()
			game.end_chapter()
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
