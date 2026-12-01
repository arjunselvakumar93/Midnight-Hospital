extends Node3D

const PlayerController = preload("res://scripts/player.gd")
const Interaction = preload("res://scripts/interaction.gd")
var hospital: Node3D
var player: PlayerController
var hud: Label
var menu: PanelContainer
var sensitivity_slider: HSlider
var started := false
var session: Node
var mvp: Node
var navigation_guide: Node
const Startup = preload("res://scripts/startup_metrics.gd")

func _enter_tree() -> void:
	Startup.mark("scene_enter")

func _ready() -> void:
	Startup.mark("main_ready_begin")
	configure_inputs()
	hospital = get_node("HospitalFloor")
	player = PlayerController.new()
	player.position = hospital.get_node("PlayerSpawn").position
	add_child(player)
	player.status_changed.connect(update_hud)
	build_interface()
	load_settings()
	session = make_session()
	Startup.mark("procedural_begin")
	session.main = self
	add_child(session)
	Startup.mark("procedural_end")
	mvp = preload("res://scripts/gameplay/mvp.gd").new()
	mvp.main = self
	add_child(mvp)
	if OS.has_feature("web"):
		var platform = preload("res://scripts/web_platform.gd").new()
		platform.name = "WebPlatform"
		platform.main = self
		add_child(platform)
	set_simulation(false)
	update_hud()

	var campaign=get_node_or_null("/root/Campaign")
	if campaign: campaign.bind_game.call_deferred(self)

func configure_inputs() -> void:
	var bindings := {"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D,
		"sprint": KEY_SHIFT, "crouch": KEY_CTRL, "flashlight": KEY_F,
		"interact": KEY_E, "inventory": KEY_TAB, "pause": KEY_ESCAPE, "skip_intro": KEY_SPACE,
		"route_toggle": KEY_H, "hospital_map": KEY_M, "request_hint": KEY_J}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = bindings[action]
		InputMap.action_add_event(action,event)
	# Ctrl+W is browser-reserved; C is a safe physical alias on every platform.
	var crouch_key := InputEventKey.new()
	crouch_key.physical_keycode = KEY_C
	InputMap.action_add_event("crouch",crouch_key)

func build_interface() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root)
	hud = Label.new()
	hud.position = Vector2(30,25)
	hud.add_theme_font_size_override("font_size",18)
	root.add_child(hud)
	var crosshair := Label.new()
	crosshair.text = "·"
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(crosshair)
	var guide_layer := CanvasLayer.new()
	guide_layer.name = "NavigationGuide"
	add_child(guide_layer)
	var guide = preload("res://scripts/ui/navigation_guide.gd").new()
	guide.name = "GuideRuntime"
	guide.game = self
	navigation_guide = guide
	guide_layer.add_child(guide)
	var help := Label.new()
	help.name="ControlLegend"
	help.text = "WASD Move  SHIFT Sprint  CTRL Crouch  F Flashlight  TAB Inventory\nE Interact / read  ESC Pause / close"
	if OS.has_feature("web"):
		help.text = "WASD Move  SHIFT Sprint  C Crouch  F Flashlight  TAB Inventory\nE Interact  H Route  M Map  J Hint  ESC Pause"
	else:
		help.text = "WASD Move  SHIFT Sprint  CTRL/C Crouch  F Flashlight  TAB Inventory\nE Interact  H Route  M Map  J Hint  ESC Pause"
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	help.position = Vector2(30,-70)
	root.add_child(help)
	var prompt := Label.new()
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.position = Vector2(-230,45)
	prompt.custom_minimum_size.x = 460
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size",20)
	root.add_child(prompt)
	var interaction := Interaction.new()
	interaction.player = player
	interaction.prompt_label = prompt
	add_child(interaction)
	# The lifecycle installs the single professional menu after session construction.
	menu = PanelContainer.new()
	root.add_child(menu)

	# Add journal menu
	var journal_menu = preload("res://scripts/ui/journal_menu.gd").new()
	root.add_child(journal_menu)

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if mvp and mvp.intro_active:
		return
	if session and session.ended:
		return
	if event.is_action_pressed("pause"):
		if menu.visible and started:
			resume()
		else:
			pause_game()

func pause_game() -> void:
	if mvp and mvp.interface:
		mvp.interface.home()
	set_simulation(false)
	menu.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func resume() -> void:
	if session and session.ended:
		return
	started = true
	menu.hide()
	set_simulation(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func restart(resume_play: bool = true) -> void:
	player.position = hospital.get_node("PlayerSpawn").position
	player.rotation = Vector3.ZERO
	player.camera.rotation = Vector3.ZERO
	player.camera.position = Vector3(0,1.57,0)
	player.velocity = Vector3.ZERO
	player.crouched=false
	player.shape.height=player.standing_height
	player.collider.position.y=player.standing_height/2
	player.stamina = 100
	player.battery = 100
	player.flashlight_on = true
	player.health = 100
	player.damage_recovery = 0
	player.foot_distance = 0
	for door in get_tree().get_nodes_in_group("doors"):
		door.reset()
	if session:
		session.reset()
	if mvp:
		mvp.on_restart()
	if resume_play:
		resume()
	else:
		pause_game()

func update_hud() -> void:
	if not is_instance_valid(hud) or not is_instance_valid(player): return
	hud.text="HEALTH %03d   /   STAMINA %03d   /   TORCH %03d%%" % [player.health,player.stamina,player.battery]
	if session and is_instance_valid(session):
		hud.text += "\n"+session.objective()
		if mvp and is_instance_valid(mvp) and mvp.hints and session.objective_guide and is_instance_valid(session.objective_guide) and session.objective_guide.hint_level > 0:
			var hint_text = session.objective_guide.get_hint()
			hud.text += "\n[Hint: " + hint_text + "]" if hint_text else ""
		if session.notification_time>0: hud.text += "\n"+session.notice
	hud.modulate=Color(1,0.7,0.65) if player.health<35 else Color(0.82,0.9,0.86)

func save_settings(path: String = "user://settings.cfg") -> void:
	var config := ConfigFile.new()
	preload("res://scripts/platform/persistent_store.gd").load_config(config,path)
	config.set_value("controls","sensitivity",player.sensitivity)
	config.set_value("comfort","head_bob",player.head_bob)
	config.set_value("comfort","reduced_flashing",player.reduced_flashing)
	if session and session.feedback:
		for bus in session.feedback.volumes: config.set_value("audio",bus,session.feedback.volumes[bus])
	preload("res://scripts/platform/persistent_store.gd").save_config(config,path)

func load_settings(path: String = "user://settings.cfg") -> void:
	var config := ConfigFile.new()
	if preload("res://scripts/platform/persistent_store.gd").load_config(config,path)!=OK: return
	var sensitivity: Variant=config.get_value("controls","sensitivity",0.0022)
	player.sensitivity=clampf(float(sensitivity),0.0005,0.006) if typeof(sensitivity) in [TYPE_FLOAT,TYPE_INT] and is_finite(float(sensitivity)) else 0.0022
	var bob: Variant=config.get_value("comfort","head_bob",true)
	player.head_bob=bob if bob is bool else true
	var flashing: Variant=config.get_value("comfort","reduced_flashing",true)
	player.reduced_flashing=flashing if flashing is bool else true
	hospital.get_node("Lighting").reduced_flashing=player.reduced_flashing

func set_simulation(enabled: bool) -> void:
	player.active = enabled
	hud.visible = enabled
	hospital.get_node("Lighting").set_process(enabled)
	hospital.get_node("ReceptionDust").speed_scale = 1.0 if enabled else 0.0
	for door in get_tree().get_nodes_in_group("doors"):
		door.paused = not enabled
	if session and session.enemy:
		session.enemy.paused = not enabled
	if session and session.hiding and session.hiding.transition and session.hiding.transition.is_valid():
		if enabled:
			session.hiding.transition.play()
		else:
			session.hiding.transition.pause()

func show_audio_settings() -> void:
	session.ui.clear("AUDIO / NIGHT SHIFT","audio")
	for bus in session.feedback.BUSES:
		session.ui.label(bus,16)
		var slider := HSlider.new()
		slider.min_value=0; slider.max_value=1; slider.step=0.01
		slider.value=session.feedback.volumes[bus]
		slider.value_changed.connect(func(value: float): session.feedback.set_volume(bus,value); save_settings())
		session.ui.column.add_child(slider)
	session.ui.button("Back",func(): session.ui.panel.hide(); session.ui.mode=""; pause_game())

func make_session() -> Node:
	return preload("res://scripts/gameplay/session.gd").new()
