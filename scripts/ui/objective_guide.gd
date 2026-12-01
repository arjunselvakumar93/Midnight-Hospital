extends Node
## Objective presentation and progressive, game-state-aware hints.
signal objective_changed
signal hint_given

const CHAPTER_NAMES := ["The Awakening", "The Surgery", "The Forgotten", "Project Midnight", "Before Sunrise"]
const EXACT_HINTS := {
	"security_key": "The Admissions drawer in reception holds the spare security key.",
	"incident": "Read the Emergency Shutdown report in the Security Office.",
	"admission": "Read the transfer authorization on the Patient 102 desk.",
	"experiment": "Read the classified report inside Patient 103.",
	"fuse": "Open the Utility spare fuse cabinet beside the emergency panel.",
	"access_card": "Take the director's card from the table in Patient 103.",
	"surgery_order": "Read the preparation order on the surgical reception desk.",
	"surgical_card": "Open the Sterile badge cabinet in Surgical Reception.",
	"surgery_circuit": "Read the Electrical isolation schedule in Electrical Control.",
	"surgery_trial": "Read the surgical trial record in Operating Theatre B.",
	"sterile_key": "Take the isolation key from Restricted Medical Storage.",
	"morgue_register": "Read the intake register at Morgue Reception.",
	"morgue_workorder": "Read the generator work order in the Maintenance Workshop.",
	"morgue_service_key": "Take the service key from Cold Storage.",
	"morgue_audio_log": "Read the acoustic log in the Service Corridor.",
	"lab_protocol": "Read the neural isolation protocol in Observation Control.",
	"neural_clearance": "Take the neural clearance from the observation desk.",
	"lab_transcript": "Read the observation transcript in the Signal Lab.",
	"lab_audit": "Read the suppressed ethics audit in the records area.",
	"final_protocol": "Read the evacuation protocol in the lower containment wing.",
	"surface_key": "Take the surface lift key from the lower service room.",
	"final_evidence": "Read the Project Midnight master record in Staff Records.",
	"consent_ledger": "Read the original consent ledger in Evacuation Control."
}
const HINT_DETAILS := {
	"Find a way out. Investigate the main entrance.": ["Check the entrance, then look for the reception key that opens staff access.", "The next needed item is in reception.", "Open the Admissions drawer and take the security key."],
	"Unlock the security office.": ["A staff key is somewhere in reception.", "Search the Admissions drawer.", "Open the Admissions drawer with E and take the security key."],
	"Investigate the emergency shutdown in security.": ["Look for the report that explains why the ward lost power.", "The report is inside the Security Office.", "Read the Emergency Shutdown report on the office wall."],
	"Find the transfer authorization in patient records; release room 103.": ["The ward keypad needs a clue from a patient record.", "Look in Patient 102, then return to the wall keypad.", "Read the transfer authorization on the Patient 102 desk, then enter its code at the Patient 103 keypad."],
	"Prime ventilation in Operating Theatre A.": ["The surgical preparation order describes the safe first action.", "Prime ventilation in Operating Theatre A.", "Interact with Theatre A ventilation after taking the sterile badge."],
	"Start perfusion in Operating Theatre B.": ["Complete the Theatre A step before starting the second theatre.", "Go to Theatre B.", "Interact with Theatre B perfusion; ventilation must already be primed."],
	"Read the electrical schedule and restore the circuit.": ["The schedule lists the relay order.", "Read it in Electrical Control, then operate the three labeled relays.", "Use B, then A, then C. If tripped, restart at B."],
	"Restore cooling, prime fuel, then close the generator output.": ["The maintenance work order lists the safe sequence.", "Go to the Generator Room after finding the cold storage key.", "Use Cooling, Fuel, then Output, in that order."],
	"Ground, route, then contain the patient signal.": ["Read the neural isolation protocol before touching the cradle controls.", "The three controls are together in the Neural Cradle.", "Use Ground, then Signal, then Containment."],
	"Review the evidence and decide whether to disclose or erase it.": ["Collect the observation transcript and suppressed audit before deciding.", "Open the ethics review in Analysis after signal isolation.", "At the review, choose Preserve (archive) or Erase (destroy). This affects later route eligibility."],
	"Choose what leaves the hospital with you.": ["Check the master record and consent ledger before choosing.", "The evacuation controls are in the middle service area.", "Interact with Leave, Transmit (only if the archive was preserved), or Contain. This selects an ending branch."],
}

var current_objective := ""
var objective_history: Array[String] = []
var hint_level := 0
var time_since_progress := 0.0
var chapter := 1
var difficulty := "Normal"
var paused_at := 0.0
var request_level_four := false
var hint_thresholds := {"Story":[30,60,120],"Normal":[90,180,300],"Nightmare":[300,600,1000]}

func _ready() -> void:
	add_to_group("ui")

func _process(delta: float) -> void:
	if get_tree().paused or paused_at > 0:
		return
	time_since_progress += delta
	var thresholds: Array = hint_thresholds.get(difficulty, hint_thresholds["Normal"])
	if hint_level < 3 and time_since_progress >= thresholds[hint_level]:
		hint_level += 1
		hint_given.emit()

func set_objective(objective_text: String) -> void:
	if objective_text == current_objective:
		return
	current_objective = objective_text
	objective_history.append(objective_text)
	hint_level = 0
	request_level_four = false
	time_since_progress = 0.0
	objective_changed.emit()

func get_current_objective() -> String:
	return current_objective

func objective_metadata(session: Node) -> Dictionary:
	var instruction: String = session.objective() if session and session.has_method("objective") else current_objective
	var target: Dictionary = resolve_target(session, instruction)
	var object: Node = target.get("object")
	var dependencies := target_prerequisites(session, str(target.get("id", "")))
	var required_item: String = str(target.get("required_item", ""))
	if required_item.is_empty(): required_item = str(dependencies.get("item", ""))
	return {
		"chapter": CHAPTER_NAMES[clampi(chapter - 1, 0, CHAPTER_NAMES.size() - 1)],
		"title": objective_title(instruction),
		"instruction": instruction,
		"destination": str(target.get("room", "Corridor")),
		"interaction": (str(object.prompt()) if is_instance_valid(object) and object.has_method("prompt") else (str(object.display_name) if is_instance_valid(object) and "display_name" in object else "Continue along the corridor")),
		"target": target.get("position", Vector3.ZERO),
		"target_id": target.get("id", ""),
		"required_item": required_item,
		"prerequisite": dependencies.get("instruction", "None"),
		"completion": completion_condition(session, str(target.get("id", ""))),
		"hint_level": hint_level
	}

func objective_title(instruction: String) -> String:
	if instruction.is_empty(): return "Chapter complete"
	var words := instruction.trim_suffix(".").split(" ")
	var count := mini(words.size(), 7)
	return " ".join(words.slice(0, count))

func resolve_target(session: Node, instruction: String) -> Dictionary:
	if not session or not session.main:
		return {"position": Vector3.ZERO, "room": "Corridor"}
	var target_ids: Array[String] = []
	var required := ""
	var prerequisite := ""
	var normalized := instruction.to_lower()
	match chapter:
		1:
			if not session.flags.get("entrance_checked", false): target_ids = ["Mainentrance"]
			elif session.inventory.count("security_key") == 0: target_ids = ["security_key"]
			elif not session.flags.get("security_open", false): target_ids = ["Securityoffice"]
			elif not session.flags.get("shutdown_known", false): target_ids = ["incident"]
			elif not session.flags.get("ward_unlocked", false):
				if session.inventory.count("admission") == 0: target_ids = ["admission"]
				else: target_ids = ["keypad"]
			elif session.inventory.count("experiment") == 0: target_ids = ["experiment"]
			elif not session.flags.get("fuse_inserted", false) and session.inventory.count("fuse") == 0: target_ids = ["fuse"]
			elif not session.flags.get("fuse_inserted", false): target_ids = ["power"]
			elif not session.flags.get("power", false): target_ids = ["power"]
			elif not session.flags.get("exit_authorized", false):
				if session.inventory.count("access_card") == 0: target_ids = ["access_card"]
				else: target_ids = ["exit"]
			else: target_ids = ["Emergencyexit"]
		2:
			if session.inventory.count("surgery_order") == 0: target_ids = ["surgery_order"]
			elif session.inventory.count("surgical_card") == 0: target_ids = ["surgical_card"]
			elif not session.flags.get("vent", false): target_ids = ["vent"]
			elif not session.flags.get("equipment", false): target_ids = ["pump"]
			elif not session.flags.get("power", false): target_ids = ["surgery_circuit", "B"]
			elif session.inventory.count("sterile_key") == 0: target_ids = ["sterile_key"]
			elif session.inventory.count("surgery_trial") == 0: target_ids = ["surgery_trial"]
			else: target_ids = ["stair", "Emergencyexit"]
		3:
			if session.inventory.count("morgue_register") == 0: target_ids = ["morgue_register"]
			elif not session.flags.get("identity_verified", false): target_ids = ["id_013"]
			elif session.inventory.count("morgue_service_key") == 0: target_ids = ["morgue_service_key"]
			elif session.inventory.count("morgue_workorder") == 0: target_ids = ["morgue_workorder"]
			elif not session.flags.get("generator_power", false):
				if session.inventory.count("morgue_workorder") == 0: target_ids = ["morgue_workorder"]
				else:
					for id in ["cooling", "fuel", "output"]:
						if not session.flags.get("generator_" + id, false): target_ids = [id]; break
			elif session.inventory.count("morgue_audio_log") == 0: target_ids = ["morgue_audio_log"]
			elif not session.flags.get("distraction_used", false): target_ids = ["distraction"]
			elif not session.flags.get("tunnel_unlocked", false): target_ids = ["tunnel", "Room7"]
			else: target_ids = ["Emergencyexit"]
		4:
			if session.inventory.count("lab_protocol") == 0: target_ids = ["lab_protocol"]
			elif session.inventory.count("neural_clearance") == 0: target_ids = ["neural_clearance"]
			elif session.inventory.count("lab_transcript") == 0: target_ids = ["lab_transcript"]
			elif not session.flags.get("signal_isolated", false):
				for id in ["ground", "signal", "containment"]:
					if not session.flags.get("lab_" + id, false): target_ids = [id]; break
			elif session.inventory.count("lab_audit") == 0: target_ids = ["lab_audit"]
			elif not session.flags.get("decision_made", false):
				if not session.flags.get("review_open", false): target_ids = ["review"]
				else: target_ids = ["archive", "destroy"]
			else: target_ids = ["lift", "Emergencyexit"]
		5:
			if session.inventory.count("final_protocol") == 0: target_ids = ["final_protocol"]
			elif session.inventory.count("surface_key") == 0: target_ids = ["surface_key"]
			elif not session.flags.get("power", false): target_ids = ["restore"]
			elif session.inventory.count("final_evidence") == 0: target_ids = ["final_evidence"]
			elif session.inventory.count("consent_ledger") == 0: target_ids = ["consent_ledger"]
			elif not session.flags.get("ending_selected", false):
				if session.research_choice == "destroy": target_ids = ["leave", "contain"]
				else: target_ids = ["leave", "route", "contain"]
			else: target_ids = ["surface", "Emergencyexit"]
	if target_ids.is_empty():
		target_ids = [fallback_target(normalized)]
	var candidate := target_ids[0]
	if target_ids.size() > 1:
		for id in target_ids:
			var found := find_target_object(session, id)
			if is_instance_valid(found) and not found.taken:
				candidate = id; break
	var found_object := find_target_object(session, candidate)
	var position := Vector3.ZERO
	var room := "Corridor"
	if is_instance_valid(found_object):
		position = found_object.global_position
		room = room_for_position(session, position)
		required = str(found_object.item_id) if "item_id" in found_object else ""
	else:
		var door: Node = session.get_door(candidate) if session.has_method("get_door") else null
		if is_instance_valid(door):
			position = door.global_position; room = str(door.display_name)
		else:
			position = session.main.hospital.get_node("PlayerSpawn").global_position
	if candidate == "keypad": position = Vector3(1.83, 1.45, -17.55); room = "Patient 103 keypad"
	if candidate in ["Securityoffice"]: room = "Security Office"
	if candidate == "Mainentrance": room = "Main Entrance"
	if candidate == "Emergencyexit": room = "Emergency Exit"
	var lock := locked_door_on_route(session, session.main.player.global_position, position)
	if lock and not candidate.begins_with("Room") and candidate != "Emergencyexit":
		var unmet := lock_prerequisite_target(session, lock)
		if not unmet.is_empty():
			candidate = unmet; found_object = find_target_object(session, candidate)
			if is_instance_valid(found_object): position = found_object.global_position; room = room_for_position(session, position); required = str(found_object.item_id)
		else:
			candidate = str(lock.name); found_object = null; position = lock.global_position
			room = "Unlockable doorway: " + str(lock.display_name)
	return {"id": candidate, "position": position, "room": room, "object": found_object, "required_item": required, "prerequisite": prerequisite, "locked_door": lock}

func fallback_target(text: String) -> String:
	if text.contains("emergency") or text.contains("exit") or text.contains("surface"): return "Emergencyexit"
	if text.contains("power") or text.contains("circuit") or text.contains("generator"): return "PowerPanel"
	return ""

func target_prerequisites(session: Node, id: String) -> Dictionary:
	match chapter:
		1:
			if id=="security_key": return {"item":"", "instruction":"None; key is in the reception drawer."}
			if id=="Securityoffice": return {"item":"security_key", "instruction":"Security key from the reception Admissions drawer."}
			if id=="incident": return {"item":"", "instruction":"Security Office must be open."}
			if id=="admission": return {"item":"", "instruction":"Open the Security Office and read its shutdown report first."}
			if id=="keypad": return {"item":"admission", "instruction":"Read the transfer authorization in Patient 102."}
			if id=="experiment": return {"item":"", "instruction":"Read the transfer record, then enter its code at the Patient 103 keypad."}
			if id=="fuse": return {"item":"", "instruction":"Release Patient 103 by entering the code from the transfer authorization."}
			if id=="power": return {"item":"fuse", "instruction":"Spare fuse from Utility Storage."}
			if id=="access_card": return {"item":"experiment", "instruction":"Read the classified report inside Patient 103."}
			if id=="exit": return {"item":"access_card", "instruction":"Restore emergency power and take the director's card."}
		2:
			if id=="surgical_card": return {"item":"surgery_order", "instruction":"Read the preparation order before taking the sterile badge."}
			if id=="vent": return {"item":"surgical_card", "instruction":"Take the sterile badge from Surgical Reception."}
			if id=="pump": return {"item":"", "instruction":"Prime Theatre A ventilation first."}
			if id in ["B","A","C"]: return {"item":"surgery_circuit", "instruction":"Start both theatre systems; follow the electrical schedule."}
			if id=="stair": return {"item":"sterile_key and surgery_trial", "instruction":"Restore power, collect the restricted-storage key and the Theatre B trial record."}
		3:
			if id=="id_013": return {"item":"morgue_register", "instruction":"Read the intake register first."}
			if id in ["cooling","fuel","output"]: return {"item":"morgue_workorder and morgue_service_key", "instruction":"Read the generator work order and unlock the Generator Room with its service key."}
			if id=="distraction": return {"item":"morgue_audio_log", "instruction":"Restore generator power and read the acoustic log."}
			if id=="tunnel": return {"item":"morgue_service_key and morgue_audio_log", "instruction":"Restore power, read the acoustic log and use the powered vibration decoy."}
		4:
			if id in ["ground","signal","containment"]: return {"item":"lab_protocol and neural_clearance", "instruction":"Read the protocol and obtain neural clearance before operating the cradle."}
			if id=="review": return {"item":"lab_audit", "instruction":"Isolate the signal and recover the suppressed audit."}
			if id in ["archive","destroy"]: return {"item":"lab_transcript and lab_audit", "instruction":"Open the review after signal isolation; collect both evidence records."}
		5:
			if id=="restore": return {"item":"final_protocol and surface_key", "instruction":"Read the evacuation protocol and take the lower service key."}
			if id in ["leave","route","contain"]: return {"item":"final_evidence and consent_ledger", "instruction":"Restore lift power and recover both records. Transmit is available only if the archive was preserved."}
			if id=="surface": return {"item":"ending choice", "instruction":"Choose an eligible ending route first."}
	return {"item":"", "instruction":"Follow the current chapter objective."}

func completion_condition(session: Node, id: String) -> String:
	if id=="keypad": return "Room 103 releases when the transfer authorization code is accepted."
	if chapter==4 and id in ["archive","destroy"]: return "Your selected research decision is saved and carried into the finale."
	if chapter==5 and id in ["leave","route","contain"]: return "The selected ending branch remains eligible at the surface exit."
	return "The objective advances when the required item is collected or interaction succeeds."

func find_target_object(session: Node, id: String) -> Node:
	if id.is_empty(): return null
	for object in session.objects:
		if not is_instance_valid(object): continue
		if object.name == id or object.item_id == id or object.display_name.to_lower().contains(id.to_lower()):
			if object.kind == "chapter" and object.item_id == id: return object
			if object.name == id or object.item_id == id: return object
	for door in session.get_tree().get_nodes_in_group("doors"):
		if door.name == id or door.display_name.to_lower().contains(id.to_lower()): return door
	return null

func room_for_position(session: Node, position: Vector3) -> String:
	var nearest := "Main Corridor"
	var best := INF
	for door in session.get_tree().get_nodes_in_group("doors"):
		if door.name in ["Mainentrance", "Emergencyexit"]: continue
		var distance: float = door.global_position.distance_to(position)
		if distance < best: best = distance; nearest = str(door.display_name)
	return nearest if best < 7.0 else "Main Corridor"

func locked_door_on_route(session: Node, from: Vector3, to: Vector3) -> Node:
	if not session.navigation.synchronized: return null
	var map: RID = session.main.get_world_3d().navigation_map
	var path := NavigationServer3D.map_get_path(map, NavigationServer3D.map_get_closest_point(map, from), NavigationServer3D.map_get_closest_point(map, to), true)
	if path.size() < 2: return null
	var best_door: Node = null
	var best_distance := INF
	for door in session.get_tree().get_nodes_in_group("doors"):
		if not door.locked: continue
		var normal: Vector3=door.global_transform.basis.z
		var from_side: float=(from-door.global_position).dot(normal)
		var to_side: float=(to-door.global_position).dot(normal)
		if from_side*to_side>=-.05: continue
		if nearest_path_distance(path, door.global_position) > 1.7: continue
		var d := from.distance_to(door.global_position)
		if d < best_distance and d < from.distance_to(to): best_distance = d; best_door = door
	return best_door

func nearest_path_distance(path: PackedVector3Array, point: Vector3) -> float:
	var result := INF
	for i in range(path.size()-1):
		var start: Vector3=path[i];var segment: Vector3=path[i+1]-start
		var t:=clampf((point-start).dot(segment)/maxf(segment.length_squared(),.0001),0.0,1.0)
		result=minf(result,point.distance_to(start+segment*t))
	if path.size()==1: result=point.distance_to(path[0])
	return result

func lock_prerequisite_target(session: Node, door: Node) -> String:
	if not door.required_key.is_empty() and session.inventory.count(door.required_key) == 0: return door.required_key
	if not door.required_flag.is_empty() and not session.flags.get(door.required_flag, false):
		match chapter:
			1:
				if door.name == "Securityoffice": return "security_key"
				if door.name == "Patient103": return "keypad" if session.inventory.count("admission") > 0 else "admission"
			2: return "surgery_order" if session.inventory.count("surgery_order") == 0 else ("surgical_card" if session.inventory.count("surgical_card") == 0 else "")
			3: return "id_013" if door.name == "Room3" else ("morgue_service_key" if door.name == "Room6" else "tunnel")
			4: return "neural_clearance" if door.name == "Room2" else "review"
	return ""

func get_hint() -> String:
	if current_objective.is_empty(): return "Explore the area and look for the next objective."
	if hint_level <= 0: return ""
	var details: Array = HINT_DETAILS.get(current_objective, [])
	if details.is_empty():
		details = ["Follow the chapter objective and examine nearby rooms.", "Destination: " + str(objective_metadata(get_parent()).destination) + ".", "Use E on the highlighted objective. Check its prerequisite if a door is locked."]
	if hint_level >= 4 and request_level_four: return "Exact solution requested: " + exact_solution()
	if hint_level <= details.size(): return str(details[hint_level - 1])
	return str(details[-1])

func exact_solution() -> String:
	match chapter:
		1: return "Room 103 code: 0317. Use the keypad beside Patient 103 after reading the transfer authorization."
		2: return "Prime ventilation, start perfusion, then close relays B, A, C."
		3: return "Confirm subject 013; generator order is Cooling, Fuel, Output. Use the powered vibration decoy before releasing the tunnel."
		4: return "Protocol order: Ground, Signal, Containment. Review the evidence before choosing Archive or Destroy."
		5: return "Read the protocol, take the lift key, restore power, read both records, then select an eligible route."
	return ""

func request_hint() -> void:
	if hint_level < 3: hint_level += 1
	else: request_exact_solution()
	hint_given.emit()

func request_exact_solution() -> void:
	request_level_four = true
	hint_level = 4
	hint_given.emit()

func next_objective() -> void:
	set_objective(get_parent().objective())

func set_chapter(new_chapter: int) -> void:
	chapter = clampi(new_chapter, 1, 5)
	current_objective = ""
	hint_level = 0
	set_objective(get_parent().objective() if get_parent() and get_parent().has_method("objective") else "")

func set_difficulty(diff: String) -> void:
	difficulty = diff if diff in ["Story", "Normal", "Nightmare"] else "Normal"
	hint_level = 0
	time_since_progress = 0.0
