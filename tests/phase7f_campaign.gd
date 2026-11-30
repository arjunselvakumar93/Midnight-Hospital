extends SceneTree
var checks:=0
var failures:=0
func check(ok:bool,words:String) -> void:
	checks+=1
	if ok:print("PASS: ",words)
	else:failures+=1;push_error("FAIL: "+words)
func _initialize() -> void:call_deferred("run")
func wait_for_chapter(manager:Node,expected:String) -> bool:
	var deadline=Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		if not manager.loading and manager.pending.is_empty() and is_instance_valid(manager.game) and manager.game.name==expected and manager.game.session.navigation.synchronized:return true
		await process_frame
	return false
func transition(manager:Node,id:int) -> bool:
	manager.state.current=id;manager.pending="";manager.request_scene("res://scenes/chapters/chapter_"+str(id)+".tscn")
	return await wait_for_chapter(manager,"Chapter"+str(id))
func finish_with_record(manager:Node,id:String,record:String) -> bool:
	var game=manager.game
	var collected=game.session.collect(record)
	game.session.finish(true)
	return collected and manager.state.completed.has(id)
func run() -> void:
	var manager=root.get_node("Campaign");var store=load("res://scripts/campaign/campaign_store.gd").new();store.path="user://phase7f-campaign-"+str(OS.get_process_id())+".json"
	manager.storage=store;manager.state=store.fresh("Normal");manager.mode="campaign";manager.pending=""
	var prior=Node3D.new();prior.name="OriginalCampaignMenu";root.add_child(prior);current_scene=prior
	manager.request_scene("res://scenes/chapters/chapter_1.tscn")
	if not await wait_for_chapter(manager,"Chapter1"):push_error("Chapter 1 did not load");quit(1);return
	check(manager.game.get_meta("chapter_id")==1,"Campaign starts at the inherited first chapter")
	check(finish_with_record(manager,"1","evacuation") and manager.state.unlocked.has(2),"Chapter 1 completion retains its record and unlocks Surgery")
	check(await transition(manager,2),"Campaign transition loads Surgery and releases the old scene")
	check(finish_with_record(manager,"2","surgery_order") and manager.state.unlocked.has(3),"Surgery completion retains evidence and unlocks the Morgue")
	check(await transition(manager,3),"Campaign transition loads the Morgue")
	check(finish_with_record(manager,"3","morgue_register") and manager.state.unlocked.has(4),"Morgue completion retains evidence and unlocks Project Midnight")
	check(await transition(manager,4),"Campaign transition loads the Project Midnight laboratory")
	manager.state.decisions["research"]="expose";store.save(manager.state)
	check(finish_with_record(manager,"4","lab_protocol") and manager.state.unlocked.has(5),"Laboratory completion persists the ethics choice and unlocks the finale")
	check(await transition(manager,5),"Campaign transition loads the final surface route")
	manager.state.decisions["evacuation"]="route"
	check(finish_with_record(manager,"5","final_protocol"),"Final campaign completion is recorded")
	check(manager.state.completed.size()==5 and manager.state.evidence.size()==5,"Campaign archive retains all five chapter records and completions")
	check(manager.state.endings.has("Disclosure") and manager.state.decisions.research=="expose" and manager.state.decisions.evacuation=="route","Research and evacuation choices produce the earned Disclosure ending")
	check(manager.state.unlocked==[1,2,3,4,5],"Campaign progression unlocks chapters in order")
	manager.game.queue_free();manager.game=null;manager.mode="demo";manager.pending="";manager.state={};current_scene=null
	if FileAccess.file_exists(store.path):DirAccess.remove_absolute(ProjectSettings.globalize_path(store.path))
	for suffix in [".bak",".tmp"]:
		if FileAccess.file_exists(store.path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(store.path+suffix))
	await process_frame;await physics_frame
	print("Phase 7F campaign: ",checks," checks; ",failures," failures");quit(1 if failures else 0)
