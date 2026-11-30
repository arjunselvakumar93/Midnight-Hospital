extends SceneTree
var checks:=0
var failures:=0
func check(ok:bool,words:String) -> void:
	checks+=1
	if ok:print("PASS: ",words)
	else:failures+=1;push_error("FAIL: "+words)
func _initialize() -> void:call_deferred("run")
func item(game:Node,id:String) -> Node:
	for obj in game.session.objects:
		if obj.item_id==id:return obj
	return null
func wait_for_chapter(manager:Node) -> bool:
	var deadline=Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		if not manager.loading and manager.pending.is_empty() and is_instance_valid(manager.game) and manager.game.name=="Chapter4" and manager.game.session.navigation.synchronized:return true
		await process_frame
	return false
func run() -> void:
	var manager=root.get_node("Campaign");var store=load("res://scripts/campaign/campaign_store.gd").new();store.path="user://phase7d-campaign-"+str(OS.get_process_id())+".json"
	manager.storage=store;manager.state=store.fresh("Normal");manager.state.unlocked=[1,2,3,4];manager.mode="campaign";manager.pending=""
	var prior=Node3D.new();prior.name="EarlierChapter";root.add_child(prior);current_scene=prior
	check(manager.load_chapter(4,"new"),"Unlocked laboratory chapter starts independently")
	if not await wait_for_chapter(manager):push_error("Chapter 4 did not finish loading");quit(1);return
	var game=manager.game;var session=game.session
	check(not is_instance_valid(prior),"Laboratory transition releases the preceding scene")
	check(game.get_meta("chapter_id")==4 and session.document_total()==3,"Project Midnight uses its own identity and evidence total")
	check(game.hospital.get_node_or_null("Furniture/Room0")!=null and game.hospital.get_node_or_null("Furniture/Room7")!=null,"Eight observation, consent, signal, cradle and containment spaces are present")
	check(session.navigation.polygon_total>100 and session.director.events().size()==4,"Baked laboratory navigation and four chapter-specific events load")
	check(session.enemy.get_script().resource_path=="res://scripts/enemy/listener.gd" and session.enemy.vision_distance<5,"The Listener returns with the shared AI and calibrated short vision")
	var access= session.get_door("Room2");check(access.locked,"Neural signal lab is clearance-gated")
	check(session.perform(item(game,"ground")).contains("protocol"),"Signal controls require the protocol record")
	check(session.collect("lab_protocol") and session.collect("neural_clearance"),"Protocol and clearance can be collected")
	access.interact(game.player);check(not access.locked and session.flags.lab_access,"Clearance opens only the restricted signal lab")
	check(session.collect("lab_transcript") and session.collect("lab_audit"),"Subject transcript and suppressed ethics audit are recoverable")
	check(session.perform(item(game,"signal")).contains("protocol order") and not session.flags.get("lab_signal",false),"Out-of-order signal setup is rejected")
	session.perform(item(game,"ground"));session.perform(item(game,"signal"));session.perform(item(game,"containment"))
	check(session.flags.get("signal_isolated",false) and session.flags.get("enemy_introduced",false),"Ground-signal-containment sequence isolates the patient and activates the Listener")
	check(session.perform(item(game,"archive")).contains("ethics review"),"The consequential choice remains unavailable before review")
	check(session.perform(item(game,"review")).is_empty() and session.flags.review_open,"Evidence-gated ethics review can be opened")
	check(session.perform(item(game,"archive")).is_empty() and session.flags.archive_preserved,"Archive choice preserves the record and opens the exit route")
	check(manager.state.decisions.get("research")=="expose" and not session.get_door("Emergencyexit").locked,"Disclosure decision is stored in the campaign and releases the lift")
	game.player.active=true;game.player.position=Vector3(0,.1,-44);session._process(0)
	check(session.ended and manager.state.completed.has("4") and manager.state.unlocked.has(5),"Lift escape records chapter completion and unlocks the final route")
	manager.mode="demo";manager.pending="";game.queue_free();manager.game=null;current_scene=null
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(store.path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(store.path+suffix))
	await process_frame;await physics_frame
	print("Phase 7D: ",checks," checks; ",failures," failures");quit(1 if failures else 0)
