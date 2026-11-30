extends Node
## Versioned, checksummed snapshots. Validate before mutating a live session.
signal snapshot_captured(data: Dictionary)
var storage_key := "checkpoint"
const VERSION=1
const FLAGS=["entrance_checked","security_open","shutdown_known","ward_unlocked","fuse_inserted","power","exit_authorized","enemy_introduced"]
const Catalog=preload("res://scripts/gameplay/catalog.gd")
const Store=preload("res://scripts/platform/persistent_store.gd")
var game: Node
var controller: Node
var save_path := "user://checkpoint.json"
var memory: Dictionary={}
var error := ""
var simulate_failure := false
var persistent := true

func _ready() -> void:
	persistent=Store.supported()

func number(value: Variant, low: float, high: float) -> bool:
	return typeof(value) in [TYPE_FLOAT,TYPE_INT] and is_finite(float(value)) and float(value)>=low and float(value)<=high
func vector(value: Variant) -> bool:
	if game.has_method("valid_save_position"): return game.valid_save_position(value)
	return value is Array and value.size()==3 and number(value[0],-9,9) and number(value[1],0,3) and number(value[2],-28,12)
func validate(data: Variant) -> bool:
	if not data is Dictionary or data.get("version")!=VERSION: return false
	for key in ["inventory","flags","objects","doors","enemy","horror","stats"]:
		if not data.get(key) is Dictionary: return false
	if not preload("res://scripts/gameplay/difficulty.gd").PROFILES.has(data.get("difficulty","")): return false
	if not vector(data.get("position")) or not number(data.get("health"),1,100) or not number(data.get("battery"),0,100): return false
	if not data.get("flashlight") is bool or not data.get("crouched") is bool or not number(data.get("stamina"),0,100): return false
	if not number(data.get("collected"),0,10000): return false
	if not number(data.get("yaw"),-100,100) or not number(data.get("pitch"),-1.45,1.45) or not number(data.get("elapsed"),0,864000): return false
	for id in data.inventory:
		var definition: Dictionary=Catalog.definition(str(id))
		if definition.is_empty() or not number(data.inventory[id],1,99) or float(data.inventory[id])!=floorf(data.inventory[id]): return false
		if definition.get("unique",false) and data.inventory[id]!=1: return false
	for flag in data.flags:
		if flag not in (game.allowed_flags() if game.has_method("allowed_flags") else FLAGS) or not data.flags[flag] is bool: return false
	if game.has_method("validate_chapter_flags"):
		if not game.validate_chapter_flags(data): return false
	else:
		if data.flags.get("power",false) and not data.flags.get("fuse_inserted",false): return false
		if data.flags.get("exit_authorized",false) and (not data.flags.get("power",false) or not data.inventory.has("access_card")): return false
		if data.flags.get("enemy_introduced",false) and not data.inventory.has("experiment"): return false
		if data.inventory.has("access_card") and not data.inventory.has("experiment"): return false
	if data.objects.size()!=game.objects.size(): return false
	for item in game.objects:
		var record: Variant=data.objects.get(str(item.name))
		if not record is Dictionary or not record.get("taken") is bool or not record.get("opened") is bool: return false
	for door in get_tree().get_nodes_in_group("doors"):
		if not data.doors.get(str(door.name)) is bool: return false
	if not vector(data.enemy.get("position")) or not vector(data.enemy.get("last_known")): return false
	if data.enemy.get("state","") not in ["Dormant","Idle","Patrol","Suspicious","Investigate","Chase","Search","Attack","Return"]: return false
	if str(data.horror.get("seed","")).length()>20 or str(data.horror.get("state","")).length()>20: return false
	if not data.horror.get("triggered") is Dictionary or not data.horror.get("visits") is Dictionary: return false
	for id in data.horror.triggered:
		var found := false
		for event in game.director.events():
			if event.id==id: found=true
		if not found or not data.horror.triggered[id] is bool: return false
	for zone in data.horror.visits:
		var zones=["reception","corridor","patient","nurse","security","utility"]
		if game.has_method("allowed_horror_zones"): zones.append_array(game.allowed_horror_zones())
		if zone not in zones or not number(data.horror.visits[zone],0,864000): return false
	if not number(data.horror.get("count"),0,100000) or not str(data.horror.get("seed","")).is_valid_int() or not str(data.horror.get("state","")).is_valid_int(): return false
	for key in ["damage","resources"]:
		if not number(data.stats.get(key),0,1000000): return false
	return true

func capture() -> Dictionary:
	var player=game.main.player
	var items: Dictionary={}
	for item in game.objects: items[str(item.name)]={"taken":item.taken,"opened":item.opened}
	var doors: Dictionary={}
	for door in get_tree().get_nodes_in_group("doors"): doors[str(door.name)]=absf(door.target_angle)>0.1
	return {"version":VERSION,"difficulty":controller.difficulty,"position":[player.position.x,maxf(0.05,player.position.y),player.position.z],"yaw":wrapf(player.rotation.y,-PI,PI),"pitch":player.camera.rotation.x,"flashlight":player.flashlight_on,"crouched":player.crouched,"stamina":player.stamina,"health":player.health,"battery":player.battery,"inventory":game.inventory.contents.duplicate(true),"flags":game.flags.duplicate(true),"objects":items,"doors":doors,"collected":game.collected_total,"elapsed":game.elapsed,"enemy":{"position":[game.enemy.position.x,maxf(0.05,game.enemy.position.y),game.enemy.position.z],"last_known":[game.enemy.last_known.x,maxf(0.05,game.enemy.last_known.y),game.enemy.last_known.z],"state":game.enemy.state},"horror":{"triggered":game.director.triggered.duplicate(true),"visits":game.director.visits.duplicate(true),"count":game.director.event_count,"seed":str(game.director.rng.seed),"state":str(game.director.rng.state)},"stats":controller.stats.duplicate(true)}

func write_checkpoint() -> bool:
	error=""
	if game.main.player.hidden or game.hiding.transitioning or game.ended or not game.navigation.synchronized: return false
	var data := capture()
	if not validate(data): error="Checkpoint state is not valid."; return false
	memory=data.duplicate(true)
	if simulate_failure: error="Storage unavailable; checkpoint kept for this session."; return false
	var text := JSON.stringify(data)
	var envelope := JSON.stringify({"schema":VERSION,"payload":text,"sha256":text.sha256_text()})
	if OS.has_feature("web"):
		var previous := Store.read(storage_key)
		if not decode_envelope(previous).is_empty() and not Store.write(storage_key+"-backup",previous):
			error="Browser storage unavailable; checkpoint kept for this session."; return false
		if not Store.write(storage_key,envelope):
			error="Browser storage unavailable; checkpoint kept for this session."; return false
		return true
	var file := FileAccess.open(save_path+".tmp",FileAccess.WRITE)
	if not file: error="Storage unavailable; checkpoint kept for this session."; return false
	file.store_string(envelope); file.flush(); file.close()
	if read_file(save_path+".tmp").is_empty():
		error="Checkpoint verification failed; previous checkpoint retained."; return false
	var path := ProjectSettings.globalize_path(save_path)
	if FileAccess.file_exists(save_path):
		if not read_file(save_path).is_empty():
			if FileAccess.file_exists(save_path+".bak"): DirAccess.remove_absolute(path+".bak")
			if DirAccess.rename_absolute(path,path+".bak")!=OK: error="Checkpoint backup failed; session copy retained."; return false
		elif DirAccess.remove_absolute(path)!=OK:
			error="Damaged checkpoint could not be replaced; session copy retained."; return false
	if DirAccess.rename_absolute(path+".tmp",path)!=OK:
		if FileAccess.file_exists(save_path+".bak"): DirAccess.rename_absolute(path+".bak",path)
		error="Checkpoint write failed; previous checkpoint retained."; return false
	if not persistent: error="Browser storage is temporary; progress may not survive closing this tab."
	return true

func read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var file := FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()>131072: return {}
	return decode_envelope(file.get_as_text())

func read_checkpoint() -> Dictionary:
	return decode_envelope(Store.read("checkpoint")) if OS.has_feature("web") else read_file(save_path)
func read_backup() -> Dictionary:
	return decode_envelope(Store.read(storage_key+"-backup")) if OS.has_feature("web") else read_file(save_path+".bak")
func decode_envelope(text: String) -> Dictionary:
	if text.is_empty(): return {}
	var envelope: Variant=decode_json(text)
	if not envelope is Dictionary or envelope.get("schema")!=VERSION or not envelope.get("payload") is String: return {}
	if envelope.get("sha256","")!=envelope.payload.sha256_text(): return {}
	var data: Variant=decode_json(envelope.payload)
	return data if validate(data) else {}

func decode_json(text: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(text)!=OK: return null
	return parser.data

func available() -> bool:
	return not memory.is_empty() or not read_checkpoint().is_empty() or not read_backup().is_empty()

func restore() -> bool:
	error=""
	var data := memory.duplicate(true) if not memory.is_empty() else read_checkpoint()
	if data.is_empty(): data=read_backup()
	if not validate(data): error="No valid checkpoint. Start a new game; damaged data was not applied."; return false
	if not game.navigation.synchronized: error="Navigation is still preparing. Try Continue again."; return false
	game.main.restart(false)
	controller.difficulty=data.difficulty
	preload("res://scripts/gameplay/difficulty.gd").apply(game,controller.difficulty)
	game.flags=data.flags.duplicate(true)
	game.inventory.contents=data.inventory.duplicate(true)
	game.elapsed=data.elapsed
	game.collected_total=int(data.collected)
	controller.stats=data.stats.duplicate(true)
	for item in game.objects:
		var record: Dictionary=data.objects[str(item.name)]
		item.taken=record.taken; item.opened=record.opened
		if item.kind in ["drawer","cabinet"]:
			item.get_node("Moving").position.z=0.33 if item.opened else 0.0
			item.get_node("Contents").visible=not item.taken
		else:
			item.visible=not item.taken; item.collision_layer=0 if item.taken else 1
	if game.has_method("restore_chapter_flags"):
		game.restore_chapter_flags()
	else:
		for id in ["Securityoffice","Patient103","Emergencyexit"]:
			var flag: String={"Securityoffice":"security_open","Patient103":"ward_unlocked","Emergencyexit":"exit_authorized"}[id]
			game.get_door(id).locked=not game.flags.get(flag,false)
	for door in get_tree().get_nodes_in_group("doors"):
		if not door.locked and data.doors[str(door.name)]: door.target_angle=deg_to_rad(door.open_angle); door.leaf.rotation.y=door.target_angle
	game.apply_power()
	var fuse_indicator=game.get_node_or_null("PowerPanel/FuseIndicator")
	if fuse_indicator: fuse_indicator.visible=game.flags.get("fuse_inserted",false)
	var player=game.main.player
	var desired := Vector3(data.position[0],data.position[1],data.position[2])
	var closest := NavigationServer3D.map_get_closest_point(game.main.get_world_3d().navigation_map,desired)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape=player.shape; query.collision_mask=1; query.exclude=[player.get_rid()]
	query.transform=Transform3D(Basis.IDENTITY,closest+Vector3.UP*0.9)
	if closest.distance_to(desired)>1 or not player.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty(): closest=Vector3(0,0.1,8)
	player.position=closest+Vector3.UP*0.05
	player.rotation.y=data.yaw; player.camera.rotation.x=data.pitch
	player.health=data.health; player.battery=data.battery
	player.flashlight_on=data.flashlight; player.stamina=data.stamina
	player.crouched=data.crouched; player.shape.height=1.05 if player.crouched else player.standing_height
	player.collider.position.y=player.shape.height/2
	player.camera.position.y=0.92 if player.crouched else 1.57
	var enemy=game.enemy
	if game.flags.get("enemy_introduced",false):
		enemy.model.show(); enemy.collision_layer=4
		enemy.position=Vector3(data.enemy.position[0],data.enemy.position[1],data.enemy.position[2])
		if enemy.position.distance_to(player.position)<6: enemy.position=Vector3(0,0.1,-23) if player.position.z>-10 else Vector3(0,0.1,4)
		enemy.last_known=Vector3(data.enemy.last_known[0],data.enemy.last_known[1],data.enemy.last_known[2])
		enemy.change_state("Search" if data.enemy.state in ["Chase","Attack","Search","Investigate","Suspicious"] else "Idle")
		enemy.grace=5; enemy.detection=0; enemy.witnessed_spot=null
	game.director.triggered=data.horror.triggered.duplicate(true)
	game.director.visits=data.horror.visits.duplicate(true)
	game.director.event_count=int(data.horror.count)
	game.director.rng.seed=str(data.horror.seed).to_int(); game.director.rng.state=str(data.horror.state).to_int()
	game.director.since_event=0; game.director.major_cooldown=75
	game.inventory.changed.emit()
	controller.progress_signature=controller.signature()
	controller.pending_save=false
	memory=data.duplicate(true)
	game.main.resume()
	return true

func clear() -> void:
	memory.clear()
	if OS.has_feature("web"):
		Store.erase(storage_key); Store.erase(storage_key+"-backup")
		return
	for suffix in ["",".tmp",".bak"]:
		if FileAccess.file_exists(save_path+suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path+suffix))
