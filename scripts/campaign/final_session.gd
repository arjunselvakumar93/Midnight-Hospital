extends "res://scripts/gameplay/session.gd"
const EXTRA=preload("res://scripts/campaign/chapter_catalog.gd")
var ending_id=""
var research_choice=""
func make_navigation() -> NavigationRegion3D:
	var nav=super.make_navigation();nav.cache_path="res://resources/chapter_5_navigation.res";nav.prefer_cache=true;return nav
func make_enemy() -> CharacterBody3D:
	var listener=preload("res://scripts/enemy/listener.gd").new();listener.game=self;listener.position=Vector3(0,.05,-25);listener.patrol_points.assign([Vector3(0,0,-33),Vector3(0,0,-25),Vector3(0,0,-17),Vector3(0,0,-9),Vector3(0,0,0),Vector3(-5,0,-3),Vector3(5,0,-13),Vector3(0,0,-32)]);return listener
func make_director() -> Node:return preload("res://scripts/campaign/final_director.gd").new()
func build_world() -> void:
	add_object("final_protocol","document",Vector3(-5,1,1));add_object("final_evidence","document",Vector3(5,1,-9));add_object("consent_ledger","document",Vector3(-5,1,-19));add_object("surface_key","pickup",Vector3(5,1,-29))
	add_object("battery","pickup",Vector3(-5,1,-9));add_object("medkit","pickup",Vector3(5,1,-19))
	for entry in [["restore",Vector3(-5,1.3,-1),"Restore emergency lift power"],["leave",Vector3(-3.5,1.3,-13),"Leave the hospital without broadcasting"],["route",Vector3(0,1.3,-13),"Transmit the preserved record"],["contain",Vector3(3.5,1.3,-13),"Seal the experiment below"],["surface",Vector3(0,1.3,-33),"Unlock the surface exit"]]:add_object(entry[0],"chapter",entry[1],entry[2])
func _ready() -> void:
	super._ready();enemy.position=Vector3(0,.05,-25);enemy.last_known=enemy.position;enemy.target=enemy.position
	var campaign=get_node_or_null("/root/Campaign");research_choice=campaign.state.decisions.get("research","") if campaign and campaign.mode=="campaign" else ""
func reset() -> void:
	super.reset();ending_id=""
func configure_doors() -> void:
	for door in get_tree().get_nodes_in_group("doors"):
		door.game=self;door.required_key="";door.required_flag=""
		door.locked=door.name=="Mainentrance" or (door.name=="Emergencyexit" and not flags.get("exit_authorized",false))
		if door.name=="Emergencyexit":door.required_flag="exit_authorized";door.lock_reason="Restore the lift and choose an ending route."
func perform(item:Node) -> String:
	if item.kind!="chapter":return super.perform(item)
	var id=item.item_id;var campaign=get_node_or_null("/root/Campaign")
	if id=="restore":
		if inventory.count("final_protocol")==0:return "Read the final evacuation protocol first."
		if inventory.count("surface_key")==0:return "Surface key required from the lower service room."
		if not flags.get("enemy_introduced",false):enemy.activate();enemy.grace=5;flags.enemy_introduced=true
		flags.power=true;apply_power();noise.emit_noise(item.global_position,11,"machinery",main.player);notify("The lift begins to rise. It will not wait.")
	elif id in ["leave","route","contain"]:
		if not flags.get("power",false):return "Restore the lift power before selecting a route."
		if inventory.count("final_evidence")==0 or inventory.count("consent_ledger")==0:return "Read both the research evidence and original consent ledger."
		if id=="route" and research_choice!="expose":return "The archive was erased earlier. There is no record left to transmit."
		ending_id=resolve_ending(research_choice,id)
		flags.ending_selected=true
		if campaign and campaign.mode=="campaign":
			campaign.state.decisions["evacuation"]={"leave":"leave","route":"route","contain":"contain"}[id]
			campaign.storage.save(campaign.state)
		notify("Route selected: "+id.to_upper()+". Reach the surface release control.")
	elif id=="surface":
		if not flags.get("ending_selected",false):return "Choose what leaves the hospital before opening the surface route."
		flags.exit_authorized=true;get_door("Emergencyexit").set_locked(false)
	else:return "The elevator protocol and both original records determine the final route."
	feedback.play_at("switch",item.global_position);return ""
func resolve_ending(research:String,evacuation:String) -> String:
	if evacuation=="route" and research=="expose":return "Disclosure"
	if evacuation=="contain":return "Containment"
	if research=="destroy":return "Quiet escape"
	return "Unanswered truth"
func _process(delta:float) -> void:
	if main.player.active and not ended:
		elapsed+=delta;notification_time=maxf(0,notification_time-delta)
		if flags.get("exit_authorized",false) and main.player.position.z < -43:finish(true)
	main.update_hud()
func objective() -> String:
	if ended:return ""
	if inventory.count("final_protocol")==0:return "Find the surface evacuation protocol."
	if inventory.count("surface_key")==0:return "Recover the lift key from the lower service room."
	if not flags.get("power",false):return "Restore the lift power; The Listener has heard it."
	if inventory.count("final_evidence")==0 or inventory.count("consent_ledger")==0:return "Recover the complete evidence and original consent ledger."
	if not flags.get("ending_selected",false):return "Choose what leaves the hospital with you."
	return "Reach the surface before the lift stops."
func apply_power() -> void:main.hospital.get_node("Lighting/ExitSign").visible=flags.get("power",false)
func allowed_flags() -> Array:return ["power","enemy_introduced","ending_selected","exit_authorized"]
func allowed_horror_zones() -> Array:return ["containment","records","evacuation","stairwell","surface"]
func valid_save_position(value:Variant) -> bool:
	if not value is Array or value.size()!=3:return false
	for v in value:
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(v)):return false
	return value[0]>=-9 and value[0]<=9 and value[1]>=0 and value[1]<=3 and value[2]>=-42 and value[2]<=12
func validate_chapter_flags(data:Dictionary) -> bool:
	for id in data.inventory:
		if id not in ["battery","medkit"] and EXTRA.definition(id).get("chapter",0)!=5:return false
	if data.flags.get("enemy_introduced",false) and not data.flags.get("power",false):return false
	if data.flags.get("ending_selected",false) and (not data.flags.get("power",false) or not data.inventory.has("final_evidence") or not data.inventory.has("consent_ledger")):return false
	if data.flags.get("exit_authorized",false) and not data.flags.get("ending_selected",false):return false
	return true
func progress_signature() -> String:return JSON.stringify(flags)
func document_total() -> int:return 3
