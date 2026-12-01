extends Node3D
## Session progression, item placement and puzzle rules. No persistent save is implied.
const Catalog = preload("res://scripts/gameplay/catalog.gd")
const Inventory = preload("res://scripts/gameplay/inventory.gd")
const WorldItem = preload("res://scripts/gameplay/world_interactable.gd")
const GameUI = preload("res://scripts/gameplay/game_ui.gd")
const ObjectiveGuide = preload("res://scripts/ui/objective_guide.gd")
const CinematicIntro = preload("res://scripts/ui/cinematic_intro.gd")
const NarrationSystem = preload("res://scripts/ui/narration_system.gd")
const StoryJournal = preload("res://scripts/ui/story_journal.gd")
var main: Node
var inventory = Inventory.new()
var ui: CanvasLayer
var feedback: Node
var objective_guide: Node
var cinematic_intro: Node
var narration: Node
var journal: Node
var flags: Dictionary = {}
var elapsed := 0.0
var ended := false
var collected_total := 0
@export var security_code := "0317"
var notice :=  ""
var notification_time := 0.0
var p = preload("res://scripts/props.gd").new()
var objects: Array[Node] = []
var power_lights: Array[OmniLight3D] = []
var noise: Node
var enemy: CharacterBody3D
var hiding: Node3D
var director: Node
var navigation: NavigationRegion3D

func _init() -> void:
	name = "GameSession"

func _ready() -> void:
	ui = GameUI.new()
	ui.game = self
	add_child(ui)
	feedback = preload("res://scripts/gameplay/feedback.gd").new()
	feedback.game = self
	add_child(feedback)
	inventory.changed.connect(func(): main.update_hud())
	main.player.died.connect(func(): finish(false))
	build_world()
	preload("res://scripts/startup_metrics.gd").mark("items_ready")
	configure_doors()
	noise = preload("res://scripts/enemy/noise.gd").new()
	add_child(noise)
	main.player.noise = noise
	main.player.audio_feedback = feedback
	feedback.connect_world(noise)
	hiding = preload("res://scripts/enemy/hiding.gd").new()
	hiding.game = self
	add_child(hiding)
	preload("res://scripts/startup_metrics.gd").mark("hiding_ready")
	navigation = make_navigation()
	add_child(navigation)
	navigation.call_deferred("build",main)
	preload("res://scripts/startup_metrics.gd").mark("navigation_ready")
	enemy = make_enemy()
	enemy.game = self
	add_child(enemy)
	preload("res://scripts/startup_metrics.gd").mark("enemy_ready")
	main.player.collision_mask = 5
	director = make_director()
	director.game = self
	add_child(director)
	objective_guide = ObjectiveGuide.new()
	objective_guide.name = "ObjectiveGuide"
	add_child(objective_guide)
	objective_guide.hint_given.connect(func(): main.update_hud())
	cinematic_intro = CinematicIntro.new()
	cinematic_intro.name = "CinematicIntro"
	cinematic_intro.main = main
	add_child(cinematic_intro)
	# Set chapter for objective guide
	var chapter_id = int(main.get_meta("chapter_id", 1))
	objective_guide.set_chapter(chapter_id)
	objective_guide.difficulty = main.mvp.difficulty if main and main.mvp else "Normal"
	narration = NarrationSystem.new()
	narration.main = main
	narration.feedback = feedback
	add_child(narration)
	narration.subtitle_changed.connect(func(text: String):
		if is_instance_valid(main.mvp) and is_instance_valid(main.mvp.interface.subtitle):
			main.mvp.interface.subtitle.text = text if main.mvp.subtitles else ""
	)
	journal = StoryJournal.new()
	add_child(journal)
	journal.set_chapter(chapter_id)
	var journal_menu = main.find_child("JournalMenu", true, false)
	if journal_menu:
		journal_menu.game = main
		journal_menu.journal = journal
	# Set difficulty on objective guide if available
	var difficulty_name = main.mvp.difficulty if main and main.mvp and "difficulty" in main.mvp else "Normal"
	objective_guide.difficulty = difficulty_name
	add_hollow_nurse()
	objective_guide.set_objective(objective())

func _process(delta: float) -> void:
	if main.player.active and not ended:
		elapsed += delta
		notification_time = maxf(0,notification_time-delta)
		if flags.get("exit_authorized",false) and main.player.position.z < -26.6:
			finish(true)
	if objective_guide and is_instance_valid(objective_guide): objective_guide.set_objective(objective())
	main.update_hud()

func notify(words: String) -> void:
	notice = words
	notification_time = 4.0

func objective() -> String:
	if ended:
		return ""
	if not flags.get("entrance_checked",false):
		return "Find a way out. Investigate the main entrance."
	if inventory.count("security_key") == 0:
		return "Explore reception. Find the security office spare key."
	if not flags.get("security_open",false):
		return "Unlock the security office."
	if not flags.get("shutdown_known",false):
		return "Investigate the emergency shutdown in security."
	if not flags.get("ward_unlocked",false):
		return "Find the transfer authorization in patient records; release room 103."
	if inventory.count("experiment") == 0:
		return "Read the classified report inside room 103."
	if not flags.get("fuse_inserted",false):
		return "Find the spare fuse in utility storage; fit it to the panel."
	if not flags.get("power",false):
		return "Operate the utility panel to restore emergency power."
	if not flags.get("exit_authorized",false):
		return "Authorize the north emergency exit with the director's card."
	return "Open the north emergency door and cross the vestibule."

func collect(id: String) -> bool:
	if not inventory.add(id):
		return false
	if Catalog.is_document(id):
		var document_summaries = preload("res://scripts/ui/document_summaries.gd").new()
		document_summaries.add_to_journal(journal, id)
		document_summaries.queue_narration(narration, id)
		journal.add_evidence(Catalog.document(id).get("name", id))
	collected_total += 1
	if main.mvp and id in ["battery","medkit","fuse"]: main.mvp.stats.resources+=1
	notify("Collected: "+Catalog.definition(id).name)
	feedback.cue()
	if id == "incident":
		flags.shutdown_known = true
	if id == "security_key":
		flags.entrance_checked = true
	if id == "experiment" and enemy:
		enemy.activate()
	return true

func perform(item: Node) -> String:
	match item.kind:
		"pickup", "document":
			if item.item_id == "access_card" and inventory.count("experiment")==0:
				return "Director's card is sealed with the classified report. Read the report first."
			if collect(item.item_id):
				item.taken = true
				item.hide()
				item.collision_layer = 0
				if item.kind == "document":
					ui.document(item.item_id)
		"keypad":
			ui.keypad()
		"power":
			return operate_power()
		"exit":
			return authorize_exit()
	return ""

func submit_code(code: String) -> bool:
	if code != security_code:
		return false
	flags.ward_unlocked = true
	get_door("Patient103").set_locked(false)
	notify("Ward 103 released.")
	return true

func operate_power() -> String:
	if noise:
		noise.emit_noise(get_node("PowerPanel").global_position,10,"electrical switch")
	if flags.get("power",false):
		return "Emergency bus stable."
	if not flags.get("fuse_inserted",false):
		if inventory.count("fuse") == 0:
			feedback.cue(false)
			return "Empty fuse socket. Spare cartridge: utility supply cabinet."
		inventory.consume("fuse")
		flags.fuse_inserted = true
		get_node("PowerPanel/FuseIndicator").show()
		feedback.cue()
		return "Fuse seated. Operate the panel again to energize the bus."
	flags.power = true
	apply_power()
	feedback.play_at("alarm",get_node("PowerPanel").global_position,"Sound effects",-32)
	feedback.cue()
	notify("Emergency power restored.")
	return "Emergency power restored. Authorize the north exit."

func authorize_exit() -> String:
	if not flags.get("power",false):
		return "Exit controller has no power. Restore the utility emergency bus."
	if inventory.count("access_card") == 0:
		return "Director-level card required. Search restricted room 103."
	flags.exit_authorized = true
	get_door("Emergencyexit").set_locked(false)
	feedback.cue()
	return "Exit released. Open the emergency door and leave."

func get_door(id: String) -> Node:
	return main.hospital.get_node_or_null("InteractiveDoors/"+id)

func configure_doors() -> void:
	for d in get_tree().get_nodes_in_group("doors"):
		d.game = self
	var security := get_door("Securityoffice")
	if security:
		security.required_key = "security_key"
		security.locked = true
		security.lock_reason = "Spare key: reception admissions drawer."
	var ward := get_door("Patient103")
	if ward:
		ward.required_flag = "ward_unlocked"
		ward.locked = true
		ward.lock_reason = "Use the wall keypad. Transfer record: room 101."
	var exit := get_door("Emergencyexit")
	if exit:
		exit.required_flag = "exit_authorized"
		exit.locked = true
		exit.lock_reason = "Restore power, then use the exit authorization switch."

func finish(victory: bool) -> void:
	if ended:
		return
	ended = true
	main.set_simulation(false)
	var campaign=get_node_or_null("/root/Campaign")
	if victory and campaign and campaign.mode=="campaign": campaign.complete_chapter()
	else: ui.outcome(victory)

func reset() -> void:
	if is_instance_valid(narration):
		narration.skip_current_narration()
	if is_instance_valid(cinematic_intro):
		cinematic_intro.cancel_intro()
	if is_instance_valid(journal):
		journal.reset(int(main.get_meta("chapter_id", 1)))
	var hollow_nurse = get_node_or_null("HollowNurse")
	if is_instance_valid(hollow_nurse) and hollow_nurse.has_method("reset"):
		hollow_nurse.reset()
	flags.clear()
	if director: director.reset()
	inventory.reset()
	elapsed = 0
	ended = false
	collected_total = 0
	notification_time = 0
	ui.mode = ""
	ui.panel.hide()
	if hiding:
		hiding.reset()
	if enemy:
		enemy.reset()
	for item in objects:
		item.reset()
		item.collision_layer = 1
	configure_doors()
	apply_power()
	var fuse_indicator := get_node_or_null("PowerPanel/FuseIndicator")
	if fuse_indicator:
		fuse_indicator.hide()

func apply_power() -> void:
	for light in power_lights:
		light.visible = flags.get("power",false)
	main.hospital.get_node("Lighting/ExitSign").visible = flags.get("power",false)

func visibility_at(at: Vector3) -> float:
	var brightness := 0.2
	for light in main.hospital.get_node("Lighting").get_children()+power_lights:
		if light is OmniLight3D and light.visible:
			brightness = maxf(brightness,light.light_energy*clampf(1.0-at.distance_to(light.global_position)/light.omni_range,0,1))
	return clampf(brightness,0.2,1.2)

func add_object(id: String, kind: String, pos: Vector3, label: String = "", angle: float = 0) -> Node:
	var item := StaticBody3D.new()
	item.set_script(WorldItem)
	item.name = id.capitalize().replace(" ","")+str(objects.size())
	item.game = self
	item.kind = kind
	item.item_id = id
	item.display_name = label if kind in ["drawer","cabinet"] else Catalog.definition(id).get("name",label)
	item.position = pos
	item.rotation.y = angle
	add_child(item)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.35,0.10,0.33) if kind in ["pickup","document"] else Vector3(0.65,0.7,0.28)
	collision.shape = shape
	item.add_child(collision)
	if kind == "document":
		p.box(item,"Record",Vector3.ZERO,Vector3(0.23,0.025,0.31),"paper",false)
		for i in range(5):
			p.box(item,"TypeLine",Vector3(0,0.014,-0.1+i*0.04),Vector3(0.17,0.002,0.007),"black",false)
	elif kind in ["drawer","cabinet"]:
		p.box(item,"Housing",Vector3.ZERO,Vector3(0.8,0.6,0.55),"wood",false)
		var moving := p.group(item,"Moving",Vector3.ZERO)
		p.box(moving,"Front",Vector3(0,0,0.3),Vector3(0.78,0.48,0.06),"metal",false)
		p.box(moving,"Pull",Vector3(0,0,0.36),Vector3(0.2,0.04,0.04),"rust",false)
		p.box(item,"Contents",Vector3(0,0.32,0.05),Vector3(0.25,0.07,0.16),"glow",false)
	elif id == "battery":
		p.rod(item,Vector3.ZERO,0.045,0.18,"metal",Vector3(PI/2,0,0))
	elif id == "access_card":
		p.box(item,"Card",Vector3.ZERO,Vector3(0.18,0.025,0.11),"linen",false)
		p.box(item,"Stripe",Vector3(0,0.014,0),Vector3(0.16,0.005,0.025),"red",false)
	elif id == "medkit":
		p.box(item,"MedicalCase",Vector3.ZERO,Vector3(0.28,0.12,0.2),"linen",false)
		p.box(item,"Cross",Vector3(0,0.065,0),Vector3(0.13,0.01,0.035),"red",false)
		p.box(item,"Cross",Vector3(0,0.066,0),Vector3(0.035,0.01,0.13),"red",false)
	else:
		p.box(item,"Controller",Vector3.ZERO,Vector3(0.58,0.64,0.22),"metal",false)
		p.box(item,"Readout",Vector3(0,0.12,0.12),Vector3(0.42,0.16,0.02),"screen",false)
		for x in [-0.15,0,0.15]:
			for y in [-0.19,-0.06]:
				p.box(item,"Button",Vector3(x,y,0.13),Vector3(0.07,0.06,0.03),"black",false)
	var tag := p.text(item,item.display_name,Vector3(0,0.25 if kind in ["document","pickup"] else 0.48,0),0,16)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	objects.append(item)
	return item

func build_world() -> void:
	add_object("evacuation","document",Vector3(-2.5,1.25,6.9))
	add_object("security_key","drawer",Vector3(-2.6,0.65,8.3),"Admissions drawer")
	add_object("incident","document",Vector3(-5.4,0.9,-2.3))
	add_object("restricted","document",Vector3(-6.7,0.9,-2.3))
	add_object("admission","document",Vector3(-5.3,1.05,-11))
	add_object("nurse","document",Vector3(6.8,1.25,1.8))
	add_object("experiment","document",Vector3(5.7,1.06,-21))
	add_object("director","document",Vector3(7,0.85,-22))
	add_object("maintenance","document",Vector3(5.6,0.95,-7))
	add_object("access_card","pickup",Vector3(6.4,1.06,-21))
	p.box(self,"CardTable",Vector3(6.4,0.5,-21),Vector3(0.6,1.0,0.6),"wood")
	p.box(self,"DirectorTable",Vector3(7,0.4,-22),Vector3(0.8,0.8,0.7),"wood")
	p.box(self,"MaintenanceTable",Vector3(5.6,0.45,-7),Vector3(1.0,0.9,0.55),"wood")
	add_object("wristband","pickup",Vector3(-6.7,0.92,-19))
	add_object("battery","pickup",Vector3(-5.3,1.06,-10.7))
	add_object("battery","pickup",Vector3(-5.3,1.06,-21))
	add_object("medkit","pickup",Vector3(6.1,1.25,1.8))
	add_object("medkit","cabinet",Vector3(-7.7,0.7,-16.5),"Ward supply cabinet")
	add_object("fuse","cabinet",Vector3(5.5,0.7,-6),"Utility spare fuse cabinet")
	add_object("","keypad",Vector3(1.83,1.45,-17.55),"Ward 103 keypad",-PI/2)
	var panel = add_object("","power",Vector3(5.5,1.5,-13.65),"Emergency fuse panel")
	panel.name = "PowerPanel"
	var indicator := p.box(panel,"FuseIndicator",Vector3(0,-0.14,0.16),Vector3(0.32,0.1,0.08),"glow",false)
	indicator.hide()
	add_object("","exit",Vector3(1.22,1.5,-25.5),"Exit card authorization")
	# Replace the solid wall behind the original locked exit with a sealed vestibule.
	var north: Node3D = main.hospital.get_node("Architecture/NorthWall")
	north.hide()
	for child in north.get_children():
		if child is CollisionShape3D:
			child.disabled = true
	for x in [-4.9,4.9]:
		p.box(self,"ExitWallWing",Vector3(x,1.65,-26),Vector3(8.2,3.3,0.24),"wall")
	p.box(self,"ExitLintel",Vector3(0,2.85,-26),Vector3(1.6,0.9,0.24),"wall")
	p.box(self,"VestibuleFloor",Vector3(0,-0.15,-27),Vector3(4,0.3,2.5),"tile")
	p.box(self,"VestibuleEnd",Vector3(0,1.65,-28.2),Vector3(4,3.3,0.2),"wall")
	p.box(self,"VestibuleRoof",Vector3(0,3.4,-27),Vector3(4,0.2,2.5),"wall")
	for x in [-2,2]:
		p.box(self,"VestibuleSide",Vector3(x,1.65,-27),Vector3(0.2,3.3,2.5),"wall")
	for z in [-3,-12,-23,-27]:
		var light := OmniLight3D.new()
		light.position = Vector3(0,2.9,z)
		light.light_color = Color(0.56,0.72,0.66)
		light.light_energy = 0.9
		light.omni_range = 5
		add_child(light)
		power_lights.append(light)
	apply_power()

func make_navigation() -> NavigationRegion3D:
	return preload("res://scripts/enemy/hospital_navigation.gd").new()
func make_enemy() -> CharacterBody3D:
	var patient = preload("res://scripts/enemy/patient.gd").new()
	patient.game = self
	return patient
func make_director() -> Node:
	return preload("res://scripts/horror/director.gd").new()
func add_hollow_nurse() -> void:
	var ghost = preload("res://scripts/enemy/hollow_nurse.gd").new()
	ghost.name = "HollowNurse"
	ghost.main = main
	ghost.position = Vector3(0, 1.5, -15)
	add_child(ghost)
func document_total() -> int:
	return 8
