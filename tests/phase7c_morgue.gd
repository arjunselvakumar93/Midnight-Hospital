extends SceneTree
var checks:=0
var failures:=0
func check(ok: bool,text: String) -> void:
	checks+=1
	if ok:print("PASS: ",text)
	else:failures+=1;push_error("FAIL: "+text)
func _initialize() -> void:call_deferred("run")
func by_item(game:Node,id:String) -> Node:
	for item in game.session.objects:
		if item.item_id==id:return item
	return null
func wait_for_chapter(manager:Node,expected:String) -> bool:
	var deadline=Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		if not manager.loading and manager.pending.is_empty() and is_instance_valid(manager.game) and manager.game.name==expected and manager.game.session.navigation.synchronized:return true
		await process_frame
	return false
func run() -> void:
	var manager=get_root().get_node("Campaign")
	var store=load("res://scripts/campaign/campaign_store.gd").new()
	store.path="user://phase7c-test-campaign-"+str(OS.get_process_id())+".json"
	var save_path="user://phase7c-test-chapter-"+str(OS.get_process_id())+".json"
	manager.storage=store;manager.state=store.fresh("Story");manager.state.unlocked=[1,2,3];manager.mode="campaign";manager.pending="";store.save(manager.state)
	var prior=Node3D.new();prior.name="PrecedingScene";root.add_child(prior);current_scene=prior
	check(manager.load_chapter(3,"new"),"Unlocked Morgue chapter accepts a load request")
	var loaded=await wait_for_chapter(manager,"Chapter3")
	check(loaded,"Chapter 3 independently loads and reaches its baked navigation")
	if not loaded or not is_instance_valid(manager.game):print("Phase 7C: ",checks," checks; ",failures," failures");quit(1);return
	var game=manager.game;var enemy=game.session.enemy
	check(not is_instance_valid(prior),"Transition releases the prior chapter scene")
	check(game.get_meta("chapter_id")==3 and game.session.document_total()==3,"Morgue chapter identity and evidence total are separate")
	check(game.hospital.get_node_or_null("Furniture/Room0")!=null and game.hospital.get_node_or_null("Furniture/Room7")!=null,"Morgue has reception, cold rooms, workshop, generator and tunnel spaces")
	check(game.hospital.get_meta("ambience_beds").size()>=7 and game.session.hiding.spots.size()>=5,"Industrial ambience and several fair hiding spaces are chapter-specific")
	check(game.session.director.events().size()==4,"Four new morgue horror events are registered")
	check(enemy.get_script().resource_path=="res://scripts/enemy/listener.gd" and enemy.hearing_multiplier>1.5 and enemy.vision_distance<5 and enemy.patrol_points.any(func(point):return point.z < -30),"The Listener reuses the shared enemy FSM with poor vision, stronger hearing and morgue patrol routes")
	var path=NavigationServer3D.map_get_path(game.get_world_3d().navigation_map,Vector3(0,.1,8),Vector3(0,.1,-34),1,true)
	check(path.size()>3,"Baked Chapter 3 navigation reaches the restricted passage")
	enemy.activate();enemy.grace=0
	game.player.position=Vector3(0,.1,8);enemy.position=Vector3(0,.05,0);enemy.rotation.y=PI;enemy.state="Idle";enemy.paused=false
	check(not enemy.can_see_player(),"Listener cannot visually detect a player beyond its short range")
	game.player.position=Vector3(0,.1,3);enemy.position=Vector3(0,.05,0)
	check(enemy.can_see_player(),"Listener retains limited direct sight at close range")
	game.player.position=Vector3(0,.1,8);enemy.position=Vector3(0,.05,0);enemy.state="Idle"
	enemy.hear(game.player.position,1.8,"footstep",game.player)
	check(enemy.state=="Idle","Quiet crouched footsteps fall below the hearing threshold at four metres")
	var sprint_at=Vector3(0,.1,9);game.session.noise.emit_noise(sprint_at,20,"footstep",game.player)
	check(enemy.state=="Suspicious" and enemy.last_known.distance_to(sprint_at)<.01,"Loud running draws the Listener to the actual recent sound position")
	enemy.state="Idle";enemy.position=Vector3(-5.5,.05,-1);var across_wall=Vector3(5.5,.1,-1)
	check(not enemy.clear_line(across_wall+Vector3.UP),"Insulated room partition blocks direct sound transmission")
	enemy.hear(across_wall,4,"machinery",game.player)
	check(enemy.state=="Idle","Moderate machinery noise is attenuated by a closed partition")
	enemy.hear(across_wall,20,"machinery",game.player)
	check(enemy.state=="Suspicious" and enemy.last_known.distance_to(across_wall)<.01,"Loud machinery can cross the same obstacle with attenuation")
	enemy.reset();enemy.state="Idle";enemy.paused=false;enemy._process(3.2)
	check(game.session.feedback.voices.any(func(voice):return voice.bus=="Enemy" and voice.stream!=null),"Listener emits a distinct spatial breathing cue on its enemy audio bus")
	var map=game.session.get_door("Room3");var generator=game.session.get_door("Room6")
	check(map.locked and generator.locked,"Identity and generator areas begin behind their intended access gates")
	check(game.session.perform(by_item(game,"id_103")).contains("ward number"),"Incorrect room-number guess is rejected with an in-world clue")
	check(game.session.perform(by_item(game,"id_013")).contains("register"),"Identity puzzle requires its documentary clue")
	check(game.session.collect("morgue_register") and game.session.collect("morgue_service_key"),"Register and cold-storage service key can be collected")
	game.session.perform(by_item(game,"id_013"));map.interact(game.player);generator.interact(game.player)
	check(game.session.flags.identity_verified and not map.locked and game.session.flags.generator_access and not generator.locked,"Identity and service key release only their matching rooms")
	check(game.session.collect("morgue_workorder") and game.session.collect("morgue_audio_log"),"Generator and acoustic research records are collectible")
	check(game.session.perform(by_item(game,"fuel")).contains("safe sequence") and not game.session.flags.get("generator_fuel",false),"Generator refuses an unsafe order and explains the recovery sequence")
	game.session.perform(by_item(game,"cooling"))
	check(game.session.flags.get("generator_cooling",false) and game.session.flags.get("enemy_introduced",false),"First powered machinery restores cooling and introduces the Listener")
	game.session.perform(by_item(game,"fuel"));game.session.perform(by_item(game,"output"))
	check(game.session.flags.get("generator_power",false) and game.session.flags.get("generator_output",false),"Cooling-fuel-output sequence restores the generator")
	check(game.session.perform(by_item(game,"tunnel")).contains("draw"),"Tunnel release requires the Listener distraction")
	game.session.perform(by_item(game,"distraction"))
	check(game.session.flags.get("distraction_used",false) and enemy.last_known.distance_to(by_item(game,"distraction").global_position)<.01,"Powered sound lure gives the Listener a real noise location")
	game.session.perform(by_item(game,"tunnel"))
	check(game.session.flags.tunnel_unlocked and game.session.flags.exit_authorized and not game.session.get_door("Emergencyexit").locked,"Verified tunnel sequence releases the escape bulkhead")
	game.mvp.saves.save_path=save_path;game.mvp.saves.storage_key="phase7c-chapter";game.mvp.saves.memory.clear()
	var wrote=game.mvp.saves.write_checkpoint()
	if not wrote:print("SAVE ERROR: ",game.mvp.saves.error)
	check(wrote,"Morgue chapter state writes to its own save slot")
	var snapshot=game.mvp.saves.read_checkpoint()
	check(not snapshot.is_empty() and game.mvp.saves.validate(snapshot),"Morgue chapter checkpoint passes chapter-specific schema validation")
	var bad=snapshot.duplicate(true);bad["flags"]["generator_power"]=true;bad["flags"].erase("generator_output")
	check(not game.mvp.saves.validate(bad),"Impossible generator state is rejected from a save")
	game.session.finish(true)
	check(manager.state.completed.has("3") and manager.state.unlocked.has(4),"Morgue completion records statistics and unlocks Project Midnight")
	check(game.session.ui.mode=="chapter_complete" and manager.state.completed["3"].documents==3,"Campaign tunnel exit continues and records all three research documents")
	manager.mode="demo";manager.pending="";game.queue_free();manager.game=null;current_scene=null
	for suffix in ["",".bak",".tmp"]:
		for path_to_remove in [store.path+suffix,save_path+suffix]:
			if FileAccess.file_exists(path_to_remove):DirAccess.remove_absolute(ProjectSettings.globalize_path(path_to_remove))
	await process_frame;await physics_frame
	print("Phase 7C: ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
