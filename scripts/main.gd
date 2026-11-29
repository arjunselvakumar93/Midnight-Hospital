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
	session = preload("res://scripts/gameplay/session.gd").new()
	Startup.mark("procedural_begin")
	session.main = self
	add_child(session)
	Startup.mark("procedural_end")
	if OS.has_feature("web"):
		var platform = preload("res://scripts/web_platform.gd").new()
		platform.name = "WebPlatform"
		platform.main = self
		add_child(platform)
	set_simulation(false)
	update_hud()

func configure_inputs() -> void:
	var bindings := {"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D,
		"sprint": KEY_SHIFT, "crouch": KEY_CTRL, "flashlight": KEY_F,
		"interact": KEY_E, "inventory": KEY_TAB, "pause": KEY_ESCAPE}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = bindings[action]
		InputMap.action_add_event(action,event)
	if OS.has_feature("web"):
		# Ctrl+W is reserved by browsers; keep Ctrl and offer a safe web alias.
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
	var help := Label.new()
	help.text = "WASD Move  SHIFT Sprint  CTRL Crouch  F Flashlight  TAB Inventory\nE Interact / read  ESC Pause / close"
	if OS.has_feature("web"):
		help.text = "WASD Move  SHIFT Sprint  C Crouch  F Flashlight  TAB Inventory\nE Interact / read  ESC Pause / release mouse"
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
	menu = PanelContainer.new()
	menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu.position = Vector2(-240,-290)
	menu.custom_minimum_size = Vector2(480,580)
	root.add_child(menu)
	var margin := MarginContainer.new()
	for side in ["left","top","right","bottom"]:
		margin.add_theme_constant_override("margin_"+side,24)
	menu.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	margin.add_child(column)
	var title := Label.new()
	title.text = "MIDNIGHT HOSPITAL"
	title.add_theme_font_size_override("font_size",28)
	column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Some patients never left.\nMIDNIGHT / EMERGENCY EVACUATION"
	column.add_child(subtitle)
	var play := Button.new()
	play.text = "Enter / Resume"
	play.pressed.connect(resume)
	column.add_child(play)
	var reset := Button.new()
	reset.text = "Restart exploration"
	reset.pressed.connect(restart)
	column.add_child(reset)
	var label := Label.new()
	label.text = "Mouse sensitivity"
	column.add_child(label)
	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.0005
	sensitivity_slider.max_value = 0.006
	sensitivity_slider.step = 0.0001
	sensitivity_slider.value = player.sensitivity
	sensitivity_slider.value_changed.connect(func(value: float): player.sensitivity = value; save_settings())
	column.add_child(sensitivity_slider)
	var bob := CheckButton.new()
	bob.text = "Subtle head bob"
	bob.button_pressed = true
	bob.toggled.connect(func(value: bool): player.head_bob = value; save_settings())
	column.add_child(bob)
	bob.name = "HeadBob"
	var comfort := CheckButton.new()
	comfort.name = "ReducedFlashing"
	comfort.text = "Reduced flashing"
	comfort.button_pressed = true
	comfort.toggled.connect(func(value: bool): player.reduced_flashing = value; hospital.get_node("Lighting").reduced_flashing = value; save_settings())
	column.add_child(comfort)
	var audio_button := Button.new()
	audio_button.text = "Audio settings"
	audio_button.pressed.connect(show_audio_settings)
	column.add_child(audio_button)
	var fullscreen := CheckButton.new()
	fullscreen.text = "Fullscreen"
	fullscreen.toggled.connect(func(value: bool): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_WINDOWED))
	column.add_child(fullscreen)
	var quit := Button.new()
	quit.text = "Back to browser" if OS.has_feature("web") else "Quit"
	quit.pressed.connect(func():
		if OS.has_feature("web"):
			get_node("WebPlatform").return_to_launcher()
		else:
			get_tree().quit())
	column.add_child(quit)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
	if session and session.ended:
		return
	if event.is_action_pressed("pause"):
		if menu.visible and started:
			resume()
		else:
			pause_game()

func pause_game() -> void:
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
	if resume_play:
		resume()
	else:
		pause_game()

func update_hud() -> void:
	if is_instance_valid(hud):
		hud.text = "MIDNIGHT / 00:00\nHealth  %03d    Stamina  %03d    Battery  %03d%%\nFlashlight: %s" % [player.health, player.stamina, player.battery, "ON" if player.flashlight_on else "OFF"]
		if session and is_instance_valid(session.ui):
			hud.text += "\n\n"+session.objective()
			if session.notification_time > 0:
				hud.text += "\n"+session.notice
			if session.enemy and session.enemy.state in ["Chase","Attack"]:
				hud.text += "\nFootsteps quicken nearby. Break line of sight."
			if session.enemy and session.enemy.debug_enabled:
				hud.text += "\nDEV: %s | detection %.2f | last %s" % [session.enemy.state,session.enemy.detection,str(session.enemy.last_known)]

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("controls","sensitivity",player.sensitivity)
	config.set_value("comfort","head_bob",player.head_bob)
	config.set_value("comfort","reduced_flashing",player.reduced_flashing)
	if session and session.feedback:
		for bus in session.feedback.volumes: config.set_value("audio",bus,session.feedback.volumes[bus])
	config.save("user://settings.cfg")

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load("user://settings.cfg") == OK:
		player.sensitivity = float(config.get_value("controls","sensitivity",0.0022))
		player.head_bob = bool(config.get_value("comfort","head_bob",true))
		sensitivity_slider.set_value_no_signal(player.sensitivity)
		menu.find_child("HeadBob",true,false).set_pressed_no_signal(player.head_bob)
		player.reduced_flashing = bool(config.get_value("comfort","reduced_flashing",true))
		menu.find_child("ReducedFlashing",true,false).set_pressed_no_signal(player.reduced_flashing)
		hospital.get_node("Lighting").reduced_flashing = player.reduced_flashing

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
