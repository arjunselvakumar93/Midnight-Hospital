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
		if not manager.loading and manager.pending.is_empty() and is_instance_valid(manager.game) and manager.game.name=="Chapter5" and manager.game.session.navigation.synchronized:return true
		await process_frame
	return false
func run() -> void:
	var manager=root.get_node("Campaign");var store=load("res://scripts/campaign/campaign_store.gd").new();store.path="user://phase7e-campaign-"+str(OS.get_process_id())+".json"
	manager.storage=store;manager.state=store.fresh("Normal");manager.state.unlocked=[1,2,3,4,5];manager.state.current=5;manager.state.decisions["research"]="expose";manager.mode="campaign";manager.pending=""
	var prior=Node3D.new();prior.name="LabChapter";root.add_child(prior);current_scene=prior
	check(manager.load_chapter(5,"new"),"Unlocked final escape chapter starts independently")
	if not await wait_for_chapter(manager):push_error("Final chapter failed to load");quit(1);return
	var game=manager.game;var session=game.session
	check(not is_instance_valid(prior),"Final route unloads the previous chapter")
	check(game.get_meta("chapter_id")==5 and session.document_total()==3,"Final chapter has its own identity and original records")
	check(session.navigation.polygon_total>100 and session.director.events().size()>=3,"Surface wing has baked navigation and final horror events")
	var path=NavigationServer3D.map_get_path(game.get_world_3d().navigation_map,Vector3(0,.1,8),Vector3(0,.1,-38),1,true)
	check(path.size()>3,"The service corridor connects the start to the surface lift")
	check(item(game,"final_protocol")!=null and item(game,"final_evidence")!=null and item(game,"consent_ledger")!=null,"Evacuation protocol, master record and consent ledger are placed")
	check(session.resolve_ending("expose","route")=="Disclosure" and session.resolve_ending("destroy","leave")=="Quiet escape" and session.resolve_ending("expose","contain")=="Containment","Disclosure, silence and containment are distinct earned endings")
	check(session.resolve_ending("expose","leave")=="Unanswered truth","Leaving with preserved evidence records the fourth ending")
	check(session.perform(item(game,"restore")).contains("protocol"),"Lift power cannot be restored before the evacuation protocol")
	check(session.collect("final_protocol") and session.collect("surface_key"),"The route protocol and physical lift key are recoverable")
	check(session.perform(item(game,"restore")).is_empty() and session.flags.power and session.flags.enemy_introduced,"Restoring the lift activates The Listener")
	check(session.perform(item(game,"route")).contains("evidence"),"A route cannot be selected with missing final evidence")
	check(session.collect("final_evidence") and session.collect("consent_ledger"),"Master evidence and original consent record are collectible")
	check(session.perform(item(game,"route")).is_empty() and session.flags.ending_selected,"Preserved evidence unlocks the public disclosure route")
	check(session.get_door("Emergencyexit").locked,"Choosing an ending does not bypass the surface release control")
	check(session.perform(item(game,"surface")).is_empty() and not session.get_door("Emergencyexit").locked,"Surface control releases the final exit")
	game.player.active=true;game.player.position=Vector3(0,.1,-44);session._process(0)
	check(session.ended and manager.state.completed.has("5") and manager.state.endings.has("Disclosure"),"Physical surface escape earns and records the disclosure ending")
	check(session.ui.mode=="chapter_complete" and session.ui.column.get_child(0).text.contains("DISCLOSURE"),"Ending presentation identifies the earned outcome")
	manager.mode="demo";manager.pending="";game.queue_free();manager.game=null;current_scene=null
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(store.path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(store.path+suffix))
	await process_frame;await physics_frame
	print("Phase 7E: ",checks," checks; ",failures," failures");quit(1 if failures else 0)
