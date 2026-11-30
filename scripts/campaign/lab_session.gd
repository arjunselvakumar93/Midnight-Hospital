extends "res://scripts/gameplay/session.gd"
const EXTRA=preload("res://scripts/campaign/chapter_catalog.gd")
func make_navigation() -> NavigationRegion3D:
	var nav=super.make_navigation();nav.cache_path="res://resources/chapter_4_navigation.res";nav.prefer_cache=true;return nav
func make_enemy() -> CharacterBody3D:
	var listener=preload("res://scripts/enemy/listener.gd").new();listener.game=self
	listener.patrol_points.assign([Vector3(0,0,-33),Vector3(0,0,-25),Vector3(0,0,-17),Vector3(0,0,-9),Vector3(0,0,0),Vector3(-5.5,0,1),Vector3(5.5,0,-17),Vector3(5.5,0,-25)])
	return listener
func make_director() -> Node:return preload("res://scripts/campaign/lab_director.gd").new()
func build_world() -> void:
	add_object("lab_protocol","document",Vector3(5.5,1,1));add_object("neural_clearance","pickup",Vector3(-5.5,1,1))
	add_object("lab_transcript","document",Vector3(-5.5,1,-17));add_object("lab_audit","document",Vector3(5.5,1,-17))
	add_object("battery","pickup",Vector3(5.5,1,-17));add_object("medkit","pickup",Vector3(-5.5,1,-26))
	for entry in [["ground",Vector3(-5.5,1.3,-17),"Ground the neural cradle"],["signal",Vector3(-4.3,1.3,-17),"Route the carrier signal"],["containment",Vector3(-3.1,1.3,-17),"Close containment"],["review",Vector3(-5.5,1.3,-26),"Open the ethics review"],["archive",Vector3(-4.2,1.3,-26),"Preserve and disclose the complete record"],["destroy",Vector3(-6.8,1.3,-26),"Erase the record and contain the experiment"],["lift",Vector3(0,1.3,-34),"Release the containment lift"]]:add_object(entry[0],"chapter",entry[1],entry[2])
func configure_doors() -> void:
	for door in get_tree().get_nodes_in_group("doors"):
		door.game=self;door.required_key="";door.required_flag=""
		door.locked=door.name=="Mainentrance" or (door.name=="Room2" and not flags.get("lab_access",false)) or (door.name=="Room7" and not flags.get("decision_made",false)) or (door.name=="Emergencyexit" and not flags.get("exit_authorized",false))
		if door.name=="Room2":door.required_flag="lab_access";door.lock_reason="Neural clearance required from the observation desk."
		elif door.name=="Room7":door.required_flag="decision_made";door.lock_reason="The ethics review requires a documented decision."
		elif door.name=="Emergencyexit":door.required_flag="exit_authorized";door.lock_reason="Release the containment lift from analysis."
func collect(id:String) -> bool:
	var result=super.collect(id)
	if result and id=="neural_clearance":flags.lab_access=true
	return result
func perform(item:Node) -> String:
	if item.kind!="chapter":return super.perform(item)
	var id:String=item.item_id
	if id in ["ground","signal","containment"]:
		if inventory.count("lab_protocol")==0:return "Read the neural isolation protocol in observation control."
		if not flags.get("lab_access",false):return "Neural clearance is required to enter the cradle room."
		var order=["ground","signal","containment"];var next=0
		for stage in order:
			if flags.get("lab_"+stage,false):next+=1
		if next>=3:return "The patient signal is isolated."
		if id!=order[next]:
			for stage in order:flags.erase("lab_"+stage)
			flags.signal_isolated=false;return "Phase feedback. The protocol order is ground, signal, containment."
		flags["lab_"+id]=true
		if id=="ground" and not flags.get("enemy_introduced",false):enemy.activate();enemy.grace=7
		if id=="containment":flags.signal_isolated=true
		noise.emit_noise(item.global_position,9,"machinery",main.player);feedback.play_at("switch",item.global_position)
		return ""
	if id=="review":
		if not flags.get("signal_isolated",false):return "Isolate the patient signal before opening the ethics review."
		if inventory.count("lab_audit")==0:return "The sealed review references the suppressed audit file."
		flags.review_open=true;return ""
	if id in ["archive","destroy"]:
		if not flags.get("review_open",false):return "Open the ethics review before making a decision."
		if inventory.count("lab_transcript")==0 or inventory.count("lab_audit")==0:return "The review is incomplete without the observation transcript and audit."
		flags.decision_made=true;flags.archive_preserved=id=="archive";flags.exit_authorized=true
		var campaign=get_node_or_null("/root/Campaign")
		if campaign and campaign.mode=="campaign":
			campaign.state.decisions["research"]="expose" if id=="archive" else "destroy"
			campaign.storage.save(campaign.state)
		get_door("Room7").set_locked(false);get_door("Emergencyexit").set_locked(false)
		notify("The record is preserved for disclosure." if id=="archive" else "The record is erased. The patient signal remains contained.")
		return ""
	if id=="lift":
		if not flags.get("decision_made",false):return "The lift remains sealed until the research review is resolved."
		flags.exit_authorized=true;get_door("Emergencyexit").set_locked(false);return ""
	return "Follow the isolation protocol, then review the evidence and choose what survives."
func _process(delta:float) -> void:
	if main.player.active and not ended:
		elapsed+=delta;notification_time=maxf(0,notification_time-delta)
		if flags.get("exit_authorized",false) and main.player.position.z < -43:finish(true)
	main.update_hud()
func objective() -> String:
	if ended:return ""
	if inventory.count("lab_protocol")==0:return "Find the neural isolation protocol in observation control."
	if inventory.count("neural_clearance")==0:return "Recover clearance from the observation desk."
	if inventory.count("lab_transcript")==0:return "Find the subject 013 observation transcript."
	if not flags.get("signal_isolated",false):return "Ground, route, then contain the patient signal."
	if inventory.count("lab_audit")==0:return "Recover the suppressed ethics audit."
	if not flags.get("decision_made",false):return "Review the evidence and decide whether to disclose or erase it."
	return "Enter the containment lift and descend to the final service route."
func apply_power() -> void:main.hospital.get_node("Lighting/ExitSign").visible=flags.get("signal_isolated",false)
func restore_chapter_flags() -> void:configure_doors()
func allowed_flags() -> Array:
	return ["lab_access","lab_ground","lab_signal","lab_containment","signal_isolated","enemy_introduced","review_open","decision_made","archive_preserved","exit_authorized"]
func allowed_horror_zones() -> Array:return ["observation","consent","signal","cradle","theater","analysis","records","containment"]
func progress_signature() -> String:return JSON.stringify(flags)
func valid_save_position(value:Variant) -> bool:
	if not value is Array or value.size()!=3:return false
	for v in value:
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(v)):return false
	return value[0]>=-9 and value[0]<=9 and value[1]>=0 and value[1]<=3 and value[2]>=-42 and value[2]<=12
func validate_chapter_flags(data:Dictionary) -> bool:
	for id in data.inventory:
		if id not in ["battery","medkit"] and EXTRA.definition(id).get("chapter",0)!=4:return false
	if data.flags.get("lab_access",false) and not data.inventory.has("neural_clearance"):return false
	if data.flags.get("lab_signal",false) and not data.flags.get("lab_ground",false):return false
	if data.flags.get("lab_containment",false) and not data.flags.get("lab_signal",false):return false
	if data.flags.get("signal_isolated",false) and not data.flags.get("lab_containment",false):return false
	if data.flags.get("enemy_introduced",false) and not data.flags.get("lab_ground",false):return false
	if data.flags.get("review_open",false) and (not data.flags.get("signal_isolated",false) or not data.inventory.has("lab_audit")):return false
	if data.flags.get("decision_made",false) and (not data.flags.get("review_open",false) or not data.inventory.has("lab_transcript")):return false
	if data.flags.get("exit_authorized",false) and not data.flags.get("decision_made",false):return false
	return true
func document_total() -> int:return 3
