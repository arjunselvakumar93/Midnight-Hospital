extends "res://scripts/gameplay/session.gd"
const EXTRA=preload("res://scripts/campaign/chapter_catalog.gd")
func make_enemy() -> CharacterBody3D:
	var listener=preload("res://scripts/enemy/listener.gd").new()
	listener.game=self
	listener.patrol_points.assign([Vector3(0,0,-33),Vector3(0,0,-25),Vector3(0,0,-17),Vector3(0,0,-9),Vector3(0,0,0),Vector3(-5.5,0,1),Vector3(5.5,0,-17),Vector3(5.5,0,-25)])
	return listener
func _ready() -> void:
	super._ready()
	enemy.position=Vector3(0,.05,-33);enemy.last_known=enemy.position;enemy.target=enemy.position
func reset() -> void:
	flags.clear()
	if director:director.reset()
	inventory.reset()
	elapsed=0;ended=false;collected_total=0;notification_time=0
	ui.mode="";ui.panel.hide()
	if hiding:hiding.reset()
	if enemy:enemy.reset()
	for item in objects:
		item.reset();item.collision_layer=1
	configure_doors();apply_power()
func configure_doors() -> void:
	for door in get_tree().get_nodes_in_group("doors"):
		door.game=self;door.required_key="";door.required_flag=""
		door.locked=door.name=="Mainentrance" or (door.name=="Room3" and not flags.get("identity_verified",false)) or (door.name=="Room6" and not flags.get("generator_access",false)) or (door.name=="Room7" and not flags.get("tunnel_unlocked",false)) or (door.name=="Emergencyexit" and not flags.get("exit_authorized",false))
		if door.name=="Room3":door.required_flag="identity_verified";door.lock_reason="The identification panel requires the intake register."
		elif door.name=="Room6":door.required_flag="generator_access";door.lock_reason="Service key required from cold storage."
		elif door.name=="Room7":door.required_flag="tunnel_unlocked";door.lock_reason="Restore the generator and operate the tunnel release."
		elif door.name=="Emergencyexit":door.required_flag="exit_authorized";door.lock_reason="Open the restricted tunnel first."
func make_navigation() -> NavigationRegion3D:
	var nav=super.make_navigation();nav.cache_path="res://resources/chapter_3_navigation.res";nav.prefer_cache=true;return nav
func make_director() -> Node:
	return preload("res://scripts/campaign/morgue_director.gd").new()
func build_world() -> void:
	add_object("morgue_register","document",Vector3(-5.5,1,1))
	add_object("morgue_workorder","document",Vector3(-5.5,1,-17))
	add_object("morgue_audio_log","document",Vector3(5.5,1,-17))
	add_object("morgue_service_key","pickup",Vector3(5.5,1,-1))
	add_object("battery","pickup",Vector3(-5.5,1,-16))
	add_object("medkit","pickup",Vector3(-5.5,1,-25))
	for entry in [["id_013",Vector3(-5.5,1.3,2),"Confirm subject number 013"],["id_103",Vector3(-4.3,1.3,2),"Confirm room number 103"],["cooling",Vector3(-5.5,1.3,-26),"Restore chamber cooling"],["fuel",Vector3(-4.4,1.3,-26),"Prime generator fuel"],["output",Vector3(-3.3,1.3,-26),"Close generator output"],["distraction",Vector3(0,1.3,-23),"Start the vibration decoy"],["tunnel",Vector3(1.2,1.3,-34),"Release restricted tunnel"]]:add_object(entry[0],"chapter",entry[1],entry[2])
func collect(id: String) -> bool:
	var result=super.collect(id)
	if result and id=="morgue_service_key":flags.generator_access=true
	return result
func perform(item: Node) -> String:
	if item.kind!="chapter":return super.perform(item)
	var id:String=item.item_id
	if id=="id_103":return "That is the ward number. The register points to subject 013."
	if id=="id_013":
		if inventory.count("morgue_register")==0:return "Read the intake register before confirming an identity."
		flags.identity_verified=true;get_door("Room3").set_locked(false);notify("Subject 013 confirmed. The refrigerated chamber releases.")
	elif id in ["cooling","fuel","output"]:
		if inventory.count("morgue_workorder")==0:return "Read the generator work order in the workshop."
		if not flags.get("generator_access",false):return "The generator room requires the service key from cold storage."
		var sequence=["cooling","fuel","output"];var next=0
		for part in sequence:
			if flags.get("generator_"+part,false):next+=1
		if next>=3:return "Generator output is stable."
		if id!=sequence[next]:
			for part in sequence:flags.erase("generator_"+part)
			flags.generator_power=false;return "The relay trips. The work order gives the safe sequence: cooling, fuel, output."
		flags["generator_"+id]=true;flags.generator_power=id=="output"
		noise.emit_noise(item.global_position,10,"machinery",main.player)
		feedback.play_at("machinery",item.global_position,"Sound effects",-24)
		if not flags.get("enemy_introduced",false):enemy.activate();enemy.grace=7
		notify("Generator stage: "+id.to_upper()+(" / power restored" if flags.generator_power else " / machinery turns below you"))
	elif id=="distraction":
		if not flags.get("generator_power",false):return "The acoustic lure needs emergency power."
		flags.distraction_used=true
		noise.emit_noise(item.global_position,18,"machinery",main.player);feedback.play_at("machinery",item.global_position,"Sound effects",-20)
		notify("The vibration rolls down the service corridor. Move while it searches the sound.")
	elif id=="tunnel":
		if not flags.get("generator_power",false):return "Restore generator power before operating the tunnel release."
		if inventory.count("morgue_service_key")==0:return "Morgue service key required."
		if inventory.count("morgue_audio_log")==0:return "The acoustic log marks the safe vibration lure."
		if not flags.get("distraction_used",false):return "Use the powered vibration decoy to draw the Listener away from the hatch."
		flags.tunnel_unlocked=true;flags.exit_authorized=true;get_door("Room7").set_locked(false);get_door("Emergencyexit").set_locked(false);notify("Restricted tunnel released. The Listener is searching the decoy's last location.")
	else:return "The morgue controls refer to subject 013 and the generator work order."
	feedback.play_at("switch",item.global_position);return ""
func _process(delta: float) -> void:
	if main.player.active and not ended:
		elapsed+=delta;notification_time=maxf(0,notification_time-delta)
		if flags.get("exit_authorized",false) and main.player.position.z < -43:finish(true)
	main.update_hud()
func objective() -> String:
	if ended:return ""
	if inventory.count("morgue_register")==0:return "Search morgue reception for the intake register."
	if not flags.get("identity_verified",false):return "Confirm subject 013 at the identification panel."
	if inventory.count("morgue_service_key")==0:return "Recover the service key from cold storage."
	if inventory.count("morgue_workorder")==0:return "Find the generator work order in the workshop."
	if not flags.get("generator_power",false):return "Restore cooling, prime fuel, then close the generator output."
	if inventory.count("morgue_audio_log")==0:return "Read the acoustic observation log in the service corridor."
	if not flags.get("distraction_used",false):return "Power the vibration decoy and draw the Listener away from the tunnel."
	if not flags.get("tunnel_unlocked",false):return "Release the restricted maintenance tunnel."
	return "Open the tunnel bulkhead and cross into the service passage."
func apply_power() -> void:
	main.hospital.get_node("Lighting/ExitSign").visible=flags.get("generator_power",false)
func restore_chapter_flags() -> void:configure_doors()
func allowed_flags() -> Array:
	return ["identity_verified","generator_access","generator_cooling","generator_fuel","generator_output","generator_power","enemy_introduced","distraction_used","tunnel_unlocked","exit_authorized"]
func allowed_horror_zones() -> Array:
	return ["cold_storage","examination","chambers","workshop","service_corridor","generator","tunnel"]
func progress_signature() -> String:return JSON.stringify(flags)
func valid_save_position(value: Variant) -> bool:
	if not value is Array or value.size()!=3:return false
	for v in value:
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(v)):return false
	return value[0]>=-9 and value[0]<=9 and value[1]>=0 and value[1]<=3 and value[2]>=-42 and value[2]<=12
func validate_chapter_flags(data: Dictionary) -> bool:
	for id in data.inventory:
		if id not in ["battery","medkit"] and EXTRA.definition(id).get("chapter",0)!=3:return false
	if data.flags.get("identity_verified",false) and not data.inventory.has("morgue_register"):return false
	if data.flags.get("generator_access",false) and not data.inventory.has("morgue_service_key"):return false
	if data.flags.get("generator_fuel",false) and not data.flags.get("generator_cooling",false):return false
	if data.flags.get("generator_output",false) and not data.flags.get("generator_fuel",false):return false
	if data.flags.get("generator_power",false) and not data.flags.get("generator_output",false):return false
	if data.flags.get("enemy_introduced",false) and not data.flags.get("generator_cooling",false):return false
	if data.flags.get("distraction_used",false) and not data.flags.get("generator_power",false):return false
	if data.flags.get("tunnel_unlocked",false) and (not data.flags.get("distraction_used",false) or not data.inventory.has("morgue_audio_log")):return false
	if data.flags.get("exit_authorized",false) and not data.flags.get("tunnel_unlocked",false):return false
	return true
func document_total() -> int:return 3
