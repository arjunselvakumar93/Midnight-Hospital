extends SceneTree
var checks := 0
var failures := 0

func check(ok: bool, words: String) -> void:
	checks += 1
	if ok: print("PASS: ", words)
	else: failures += 1; push_error("FAIL: " + words)

func _initialize() -> void:
	call_deferred("run")

func wait_for_chapter(manager: Node, chapter: int) -> bool:
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline:
		if not manager.loading and manager.pending.is_empty() and is_instance_valid(manager.game) and int(manager.game.get_meta("chapter_id",0)) == chapter and manager.game.session.navigation.synchronized: return true
		await process_frame
	return false

func transition(manager: Node, chapter: int) -> bool:
	manager.state.current=chapter; manager.pending=""; manager.request_scene("res://scenes/chapters/chapter_"+str(chapter)+".tscn")
	return await wait_for_chapter(manager,chapter)

func run() -> void:
	var manager=root.get_node("Campaign")
	var store=load("res://scripts/campaign/campaign_store.gd").new(); store.path="user://navigation-guidance-"+str(OS.get_process_id())+".json"
	manager.storage=store; manager.state=store.fresh("Normal"); manager.mode="demo"; manager.pending=""
	var placeholder=Node3D.new(); placeholder.name="NavigationGuidanceStart"; root.add_child(placeholder); current_scene=placeholder
	manager.request_scene("res://scenes/chapters/chapter_1.tscn")
	if not await wait_for_chapter(manager,1): push_error("Chapter 1 failed to load"); quit(1); return
	var game=manager.game; var session=game.session; var guide=game.navigation_guide; var objective=session.objective_guide
	var metadata: Dictionary=objective.objective_metadata(session)
	check(metadata.instruction==session.objective() and metadata.title.length()>0,"Objective metadata follows the live chapter objective")
	check(metadata.destination=="Main Entrance" and metadata.target_id=="Mainentrance","Opening objective marks the real main entrance")
	guide.recalculate(true)
	check(guide.route_points.size()>1,"Chapter 1 route follows the baked navigation map")
	session.flags.entrance_checked=true; metadata=objective.objective_metadata(session)
	check(metadata.target_id=="security_key" and metadata.target is Vector3,"Missing security key resolves to its authored drawer")
	session.inventory.add("security_key"); metadata=objective.objective_metadata(session)
	check(metadata.target_id=="Securityoffice","Collected key advances guidance to the Security Office")
	session.flags.security_open=true; session.get_door("Securityoffice").locked=false; metadata=objective.objective_metadata(session)
	check(metadata.target_id=="incident","Security state advances to the shutdown report")
	session.collect("incident"); metadata=objective.objective_metadata(session)
	check(metadata.target_id=="admission","Shutdown report advances guidance to the transfer record")
	session.inventory.add("admission"); metadata=objective.objective_metadata(session)
	check(metadata.target_id=="keypad" and metadata.required_item=="admission","Room 103 keypad identifies its record prerequisite")
	objective.set_objective("Find the transfer authorization in patient records; release room 103.")
	objective.request_hint(); objective.request_hint(); objective.request_hint()
	check(not objective.get_hint().contains("0317"),"Level 3 hints do not reveal the keypad solution")
	objective.request_hint()
	check(objective.get_hint().contains("0317"),"Exact keypad solution appears only after the explicit strongest hint")
	check(guide.room_center(1,"Patient103")==Vector3(5.5,0,-19),"Chapter 1 map room coordinate matches the authored Patient 103 room")
	check(guide.sample_path(PackedVector3Array([Vector3.ZERO,Vector3(0,0,-9)]),1.0,12).size()>4,"Route indicator mesh uses bounded spaced samples")

	for chapter in range(2,6):
		check(await transition(manager,chapter),"Chapter "+str(chapter)+" loads with its baked navigation data")
		game=manager.game; session=game.session; guide=game.navigation_guide; objective=session.objective_guide
		metadata=objective.objective_metadata(session)
		check(metadata.instruction==session.objective() and metadata.target is Vector3,"Chapter "+str(chapter)+" objective target derives from live game state")
		guide.current_destination=metadata.target; guide.recalculate(true)
		var map: RID=game.get_world_3d().navigation_map
		if chapter==2:
			for method in session.navigation.get_method_list():
				if str(method.name).contains("rid"): print("REGION METHOD ",method.name)
			var verts: PackedVector3Array=session.navigation.navigation_mesh.get_vertices(); var nearest:=Vector3.INF;var nearest_d:=INF;var min_y:=INF;var max_y:=-INF
			for v in verts:
				min_y=minf(min_y,v.y);max_y=maxf(max_y,v.y)
				var d:=Vector2(v.x,v.z).distance_to(Vector2(0,-12));if d<nearest_d:nearest_d=d;nearest=v
			print("REGIONS ",NavigationServer3D.map_get_regions(map)," current=",session.navigation.get_region_rid()," cell=",session.navigation.navigation_mesh.cell_size," vertices=",verts.size()," nearest=",nearest," d=",nearest_d," ys=",min_y,"..",max_y)
		print("GUIDE DEBUG chapter=",chapter," guidechapter=",objective.chapter," instruction=",metadata.instruction," targetid=",metadata.target_id," target=",metadata.target," points=",guide.route_points.size()," map=",map," closest=",NavigationServer3D.map_get_closest_point(map,metadata.target)," spawn=",NavigationServer3D.map_get_closest_point(map,game.player.global_position)," owner=",NavigationServer3D.map_get_closest_point_owner(map,Vector3(0,0,-12))," iter=",NavigationServer3D.map_get_iteration_id(map)," queryhigh=",NavigationServer3D.map_get_closest_point(map,Vector3(0,3.7,-12))," region_poly=",session.navigation.polygon_total," region_map=",session.navigation.get_navigation_map()," sync=",session.navigation.synchronized)
		check(guide.route_points.size()>1,"Chapter "+str(chapter)+" destination has a valid navigation route")
		check(not metadata.prerequisite.is_empty() and not metadata.completion.is_empty(),"Chapter "+str(chapter)+" objective publishes prerequisites and completion condition")
		var map_name: String=game.navigation_guide.CHAPTER_NAMES[chapter-1]
		check(map_name.length()>0 and guide.room_center(chapter,"Room0") is Vector3,"Chapter "+str(chapter)+" map uses authored chapter room coordinates")
		if chapter==2:
			var locked: Node=session.get_door("Room6")
			var blocker=objective.locked_door_on_route(session,game.player.global_position,locked.global_position+Vector3(-3.5,0,0))
			check(is_instance_valid(blocker) and blocker.name=="Room6","Locked restricted-storage doorway is detected on the nav route")
			check(objective.lock_prerequisite_target(session,locked)=="surgery_order","Locked surgery route resolves to the required earlier order record")
		if chapter==5:
			check(session.resolve_ending("expose","route")=="Disclosure" and session.resolve_ending("destroy","route")=="Quiet escape","Guidance leaves research-dependent ending eligibility unchanged")

	var original_path: String=game.mvp.settings_path
	game.mvp.settings_path="user://navigation-preferences-"+str(OS.get_process_id())+".cfg"
	game.mvp.guidance_mode="Nightmare";game.mvp.route_enabled=false;game.mvp.markers_enabled=false;game.mvp.map_detail="Minimal";game.mvp.save_preferences()
	game.mvp.guidance_mode="Normal";game.mvp.route_enabled=true;game.mvp.load_preferences()
	check(game.mvp.guidance_mode=="Nightmare" and not game.mvp.route_enabled and not game.mvp.markers_enabled and game.mvp.map_detail=="Minimal","Independent guidance preferences persist and reload")
	game.mvp.settings_path=original_path
	if FileAccess.file_exists("user://navigation-preferences-"+str(OS.get_process_id())+".cfg"): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://navigation-preferences-"+str(OS.get_process_id())+".cfg"))
	manager.mode="demo"; manager.pending=""; manager.game.queue_free(); manager.game=null; current_scene=null
	await process_frame; await physics_frame
	print("Navigation Guidance: ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
