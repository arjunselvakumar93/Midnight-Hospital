extends Node
## Run lifecycle owns checkpoints/presentation; session continues to own puzzle rules.
const Difficulty=preload("res://scripts/gameplay/difficulty.gd")
var main: Node
var saves: Node
var interface: CanvasLayer
var visibility: Node
var batches: Node3D
var difficulty := "Normal"
var quality := "Medium"
var subtitles := true
var reduced_shake := true
var invert_y := false
var brightness := 1.0
var hints := true
var guidance_mode := "Normal"
var route_enabled := false
var markers_enabled := true
var map_detail := "Explored"
var intro_active := false
var intro_time := 0.0
var stats: Dictionary={"damage":0.0,"resources":0}
var progress_signature := ""
var pending_save := false
var save_delay := 0.0
var autosave := false
var idle_progress := 0.0
var settings_path := "user://settings.cfg"
var storage_note := ""
var normal_defaults: Dictionary={}
var shadow_defaults: Dictionary={}
var dust_amount := 40

func _ready() -> void:
	name="RunLifecycle"
	saves=preload("res://scripts/gameplay/checkpoints.gd").new()
	saves.game=main.session; saves.controller=self; add_child(saves)
	batches=preload("res://scripts/performance/static_batches.gd").new()
	add_child(batches)
	batches.build(main.hospital.get_node("Furniture"))
	for mesh in main.find_children("*","GeometryInstance3D",true,false):
		var material: Material=mesh.material_override
		if material is StandardMaterial3D: normal_defaults[material]=material.normal_enabled
	for light in main.hospital.get_node("Lighting").get_children()+main.session.power_lights:
		if light is OmniLight3D: shadow_defaults[light]=light.shadow_enabled
	dust_amount=main.hospital.get_node("ReceptionDust").amount
	quality="Low" if OS.has_feature("web") else "High"
	load_preferences()
	var launcher_override := false
	if OS.has_feature("web"):
		var preferred: Variant=JavaScriptBridge.get_interface("window").midnightPreferredQuality
		if preferred is String and preferred in ["Low","Medium","High"]: quality=preferred; launcher_override=true
	Difficulty.apply(main.session,difficulty)
	main.session.objective_guide.set_difficulty(difficulty)
	if is_instance_valid(main.get("navigation_guide")): main.get("navigation_guide").apply_preferences()
	main.session.inventory.changed.connect(func(): idle_progress=0)
	main.player.damage_received.connect(func(amount: float): stats.damage+=amount)
	visibility=preload("res://scripts/performance/room_visibility.gd").new()
	visibility.main=main; add_child(visibility)
	interface=preload("res://scripts/ui/front_end.gd").new()
	interface.controller=self; add_child(interface)
	apply_quality()
	if launcher_override: save_preferences()
	progress_signature=signature()
	if not saves.persistent: storage_note="Browser storage is temporary. Keep this tab open to retain progress."

func signature() -> String:
	if main.session.has_method("progress_signature"): return main.session.progress_signature()
	return str(main.session.flags.get("security_open",false))+str(main.session.flags.get("ward_unlocked",false))+str(main.session.flags.get("power",false))

func on_restart() -> void:
	stats={"damage":0.0,"resources":0}
	idle_progress=0; pending_save=false
	Difficulty.apply(main.session,difficulty)
	main.session.objective_guide.set_difficulty(difficulty)
	progress_signature=signature()

func begin_new(id: String, opening: bool = true) -> void:
	if not Difficulty.PROFILES.has(id): id="Normal"
	difficulty=id
	main.session.objective_guide.set_difficulty(id)
	saves.clear(); main.restart(false)
	Difficulty.apply(main.session,difficulty); Difficulty.supplies(main.session,difficulty)
	autosave=true; pending_save=true; save_delay=0.5
	if opening:
		intro_active=true; intro_time=0
		interface.skip_button.text="Skip intro [Space / Esc]"
		main.menu.hide(); main.session.ui.mode="intro"
		interface.opening.show(); interface.fade.color=Color(0,0,0,1)
		main.session.feedback.voice.bus="Dialogue"
		main.session.feedback.interface_cue("announcement","Dialogue")
		main.session.feedback.play_at("breath",main.player.global_position,"Sound effects",-34)
		if is_instance_valid(main.session.cinematic_intro):
			main.session.cinematic_intro.play_intro()
	else:
		main.resume()

func finish_intro() -> void:
	if is_instance_valid(main) and is_instance_valid(main.session) and is_instance_valid(main.session.narration):
		main.session.narration.skip_current_narration()
	if is_instance_valid(main) and is_instance_valid(main.session) and is_instance_valid(main.session.cinematic_intro):
		main.session.cinematic_intro.cancel_intro()
	intro_active=false; interface.opening.hide(); main.session.ui.mode=""
	main.session.feedback.voice.bus="Sound effects"
	main.resume()

func continue_game() -> void:
	if saves.restore():
		autosave=true
		storage_note=saves.error
	else:
		storage_note=saves.error
		main.set_simulation(false); Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		interface.home(); main.menu.show()

func return_menu() -> void:
	intro_active=false; interface.opening.hide(); autosave=false
	main.restart(false); main.started=false
	interface.home(); main.menu.show()

func _input(event: InputEvent) -> void:
	if intro_active and (event.is_action_pressed("pause") or event.is_action_pressed("skip_intro") or event.is_action_pressed("interact")):
		finish_intro(); get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if intro_active:
		intro_time+=delta
		interface.fade.color.a=clampf(1.0-(intro_time-0.7)/3.2,0,1)
		if intro_time>=4.5: interface.skip_button.text="Enter hospital"
		return
	if not main.player.active or main.session.ended: return
	var current := signature()
	if current!=progress_signature:
		progress_signature=current; pending_save=true; save_delay=0.5; idle_progress=0
	idle_progress+=delta
	if hints and idle_progress>95:
		main.session.notify("Need a direction? "+main.session.objective())
		idle_progress=0
	if autosave and pending_save:
		save_delay-=delta
		if save_delay<=0 and not main.player.hidden and not main.session.hiding.transitioning and main.session.navigation.synchronized:
			var saved: bool=saves.write_checkpoint()
			pending_save=false
			storage_note=saves.error
			main.session.notify("Checkpoint recorded." if saved else saves.error)
	if interface.subtitle:
		interface.subtitle.text=main.session.director.subtitle if subtitles and main.session.director.subtitle_time>0 else ""

func apply_quality() -> void:
	var scale: float={"Low":0.65,"Medium":0.85,"High":1.0}.get(quality,0.85)
	get_viewport().scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR
	get_viewport().scaling_3d_scale=scale
	get_viewport().positional_shadow_atlas_size=(2048 if OS.has_feature("web") else 4096) if quality=="High" else 1024
	for material in normal_defaults: material.normal_enabled=normal_defaults[material] and quality!="Low"
	for light in shadow_defaults:
		light.shadow_enabled=shadow_defaults[light] and quality=="High"
	main.player.flashlight.shadow_enabled=quality!="Low"
	main.hospital.get_node("ReceptionDust").amount=maxi(1,int(dust_amount*(0.4 if quality=="Low" else (0.7 if quality=="Medium" else 1.0))))
	main.player.invert_y=invert_y; main.player.reduced_shake=reduced_shake
	var environment: Environment=main.hospital.get_node("HospitalAtmosphere").environment
	environment.adjustment_enabled=true
	environment.adjustment_brightness=brightness
	main.session.director.reduced_intensity=bool(get_meta("reduced_scares",false))

func load_preferences() -> void:
	var file := ConfigFile.new()
	if preload("res://scripts/platform/persistent_store.gd").load_config(file,settings_path)!=OK: return
	main.load_settings(settings_path)
	main.session.feedback.load_mixer_preferences(settings_path)
	var value: Variant=file.get_value("presentation","quality",quality)
	if value in ["Low","Medium","High"]: quality=value
	subtitles=preference_bool(file,"subtitles",true)
	reduced_shake=preference_bool(file,"reduced_shake",true)
	invert_y=preference_bool(file,"invert_y",false)
	var exposure: Variant=file.get_value("presentation","brightness",1.0)
	brightness=clampf(float(exposure),0.75,1.35) if typeof(exposure) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(exposure)) else 1.0
	hints=preference_bool(file,"hints",true)
	var guidance: Variant=file.get_value("guidance","mode","Normal")
	guidance_mode=guidance if guidance in ["Story","Normal","Nightmare"] else "Normal"
	route_enabled=preference_bool_section(file,"guidance","route_enabled",guidance_mode=="Story")
	markers_enabled=preference_bool_section(file,"guidance","markers_enabled",guidance_mode!="Nightmare")
	map_detail=str(file.get_value("guidance","map_detail","Explored" if guidance_mode!="Story" else "Full"))
	if map_detail not in ["Full","Explored","Minimal"]: map_detail="Explored"
	set_meta("reduced_scares",preference_bool(file,"reduced_scares",false))

func save_preferences() -> void:
	main.save_settings(settings_path)
	var file := ConfigFile.new()
	preload("res://scripts/platform/persistent_store.gd").load_config(file,settings_path)
	for key in ["quality","subtitles","reduced_shake","invert_y","brightness","hints"]: file.set_value("presentation",key,get(key))
	file.set_value("guidance","mode",guidance_mode)
	file.set_value("guidance","route_enabled",route_enabled)
	file.set_value("guidance","markers_enabled",markers_enabled)
	file.set_value("guidance","map_detail",map_detail)
	file.set_value("presentation","reduced_scares",get_meta("reduced_scares",false))
	if preload("res://scripts/platform/persistent_store.gd").save_config(file,settings_path)!=OK: storage_note="Settings could not be persisted; they remain active this session."
	apply_quality()

func preference_bool(config: ConfigFile, key: String, fallback: bool) -> bool:
	var value: Variant=config.get_value("presentation",key,fallback)
	return value if value is bool else fallback

func preference_bool_section(config: ConfigFile, section: String, key: String, fallback: bool) -> bool:
	var value: Variant=config.get_value(section,key,fallback)
	return value if value is bool else fallback
