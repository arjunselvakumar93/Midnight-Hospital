extends CanvasLayer
## One responsive, scrollable menu; live hospital view remains the background.
var controller: Node
var root: Control
var panel: PanelContainer
var column: VBoxContainer
var subtitle: Label
var opening: Control
var fade: ColorRect
var opening_caption: Label
var skip_button: Button
var page := "home"
var clock := 0.0
var selected_difficulty := "Normal"

func _ready() -> void:
	layer=4
	root=Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(root)
	panel=PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left=24; panel.offset_top=24; panel.offset_right=-24; panel.offset_bottom=-24
	root.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	column=VBoxContainer.new(); column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation",10); scroll.add_child(column)
	panel.theme=make_theme()
	root.theme=panel.theme
	var legend=controller.main.find_child("ControlLegend",true,false)
	if legend: legend.hide()
	controller.main.session.ui.panel.theme=panel.theme
	controller.main.menu.queue_free()
	controller.main.menu=panel
	subtitle=Label.new(); subtitle.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	subtitle.offset_top=-110; subtitle.offset_bottom=-55; subtitle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; subtitle.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(subtitle)
	opening=Control.new(); opening.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.add_child(opening)
	fade=ColorRect.new(); fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); opening.add_child(fade)
	opening_caption=Label.new(); opening_caption.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	opening_caption.position=Vector2(-280,-50); opening_caption.custom_minimum_size=Vector2(560,100)
	opening_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; opening_caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	opening.add_child(opening_caption)
	skip_button=Button.new(); skip_button.text="Skip intro [Space / Esc]"
	skip_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	skip_button.position=Vector2(-280,-85); skip_button.custom_minimum_size=Vector2(250,44)
	skip_button.pressed.connect(controller.finish_intro); opening.add_child(skip_button)
	opening.hide(); home()

func make_theme() -> Theme:
	var theme := Theme.new(); theme.default_font_size=18
	var box := StyleBoxFlat.new()
	box.bg_color=Color(0.025,0.045,0.046,0.94); box.border_color=Color(0.24,0.4,0.36)
	box.set_border_width_all(1); box.set_content_margin_all(24)
	theme.set_stylebox("panel","PanelContainer",box)
	var button := StyleBoxFlat.new()
	button.bg_color=Color(0.1,0.19,0.18,0.95); button.border_color=Color(0.35,0.5,0.44)
	button.set_border_width_all(1); button.set_content_margin_all(10)
	theme.set_stylebox("normal","Button",button)
	var hover: StyleBoxFlat=button.duplicate(); hover.bg_color=Color(0.19,0.31,0.27)
	theme.set_stylebox("hover","Button",hover); theme.set_stylebox("pressed","Button",hover)
	return theme

func clear(title: String, id: String) -> void:
	column.get_parent().scroll_vertical=0
	page=id
	for node in column.get_children(): column.remove_child(node); node.queue_free()
	label("MIDNIGHT HOSPITAL",32)
	label("Some patients never left.",18)
	label(title,14)

func label(text: String, size: int = 18) -> Label:
	var node := Label.new(); node.text=text; node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size",size); column.add_child(node); return node
func button(text: String, callback: Callable, available: bool = true) -> Button:
	var node := Button.new(); node.text=text; node.disabled=not available
	node.pressed.connect(func(): controller.main.session.feedback.interface_cue(); callback.call())
	column.add_child(node); return node
func home() -> void:
	clear("00:00 / RECEPTION", "home")
	if controller.main.started and not controller.main.session.ended: button("Resume",controller.main.resume)
	var campaign=get_node_or_null("/root/Campaign")
	if campaign: button("Campaign",func():campaign.menu(self))
	# Story journal button during gameplay
	if controller.main.started and not controller.main.session.ended and controller.main.find_child("JournalMenu", true, false):
		var journal_menu = controller.main.find_child("JournalMenu", true, false)
		if journal_menu:
			button("Story So Far", func(): journal_menu.open_journal())
	button("New Game",new_game)
	button("Continue",controller.continue_game,controller.saves.available())
	if controller.main.started: button("Restart checkpoint",controller.continue_game,controller.saves.available())
	button("Settings",settings); button("Controls",controls); button("Credits",credits)
	button("Back to browser" if OS.has_feature("web") else "Quit",func():
		if OS.has_feature("web"): controller.main.get_node("WebPlatform").return_to_launcher()
		else: get_tree().quit())
	if not controller.storage_note.is_empty(): label(controller.storage_note,14)

func new_game() -> void:
	clear("NEW SHIFT / CONTENT NOTICE", "new")
	label("Psychological horror, pursuit, disturbing imagery and optional lighting changes. Reduced flashing and reduced camera shake are enabled by default.\nStarting a new game replaces the checkpoint. Settings are retained.",16)
	var select := OptionButton.new()
	for id in ["Story","Normal","Nightmare"]: select.add_item(id)
	select.selected=1; selected_difficulty="Normal"
	select.item_selected.connect(func(index: int): selected_difficulty=select.get_item_text(index))
	column.add_child(select)
	label("Story: forgiving detection, damage and supplies. Normal: standard balance. Nightmare: sharper senses, stronger attacks and fewer optional supplies. Puzzles remain identical.",16)
	button("Begin new shift",func(): controller.begin_new(selected_difficulty))
	button("Back",home)

func controls() -> void:
	clear("CONTROLS", "controls")
	label("WASD · Move\nMouse · Look\nShift · Sprint\nC / Ctrl · Crouch (use C in browsers)\nE · Interact / hide\nF · Flashlight\nTab · Inventory\nEscape · Pause / close / release mouse\nSpace / Esc · Skip opening\nFullscreen · browser toolbar or Settings",18)
	button("Back",home)
func credits() -> void:
	clear("CREDITS / PROVENANCE", "credits")
	label("Midnight Hospital\nOriginal procedural hospital, Patient, materials and synthesized audio.\nBuilt with Godot Engine and GDScript.\nWhisper/PA textures are captioned, not recorded voice acting.\nSee docs/ASSETS.md for asset provenance. Godot retains its own MIT licensing notices. No project-wide open-source license has been granted.",17)
	button("Back",home)
func toggle(text: String, value: bool, callback: Callable) -> CheckButton:
	var node := CheckButton.new(); node.text=text; node.button_pressed=value
	node.toggled.connect(callback); column.add_child(node); return node
func slider(text: String, value: float, low: float, high: float, step: float, callback: Callable) -> HSlider:
	label(text,16)
	var node := HSlider.new(); node.min_value=low; node.max_value=high; node.step=step; node.value=value
	node.value_changed.connect(callback); column.add_child(node); return node
func settings() -> void:
	clear("SETTINGS / COMFORT", "settings")
	button("Audio settings",controller.main.show_audio_settings)
	controller.main.sensitivity_slider=slider("Mouse sensitivity",controller.main.player.sensitivity,0.0005,0.006,0.0001,func(value: float): controller.main.player.sensitivity=value; controller.save_preferences())
	toggle("Invert mouse Y",controller.invert_y,func(value: bool): controller.invert_y=value; controller.save_preferences())
	slider("Brightness",controller.brightness,0.75,1.35,0.05,func(value: float): controller.brightness=value; controller.save_preferences())
	label("Graphics quality",16)
	var quality := OptionButton.new()
	for id in ["Low","Medium","High"]: quality.add_item(id)
	quality.selected=["Low","Medium","High"].find(controller.quality)
	quality.item_selected.connect(func(index: int): controller.quality=quality.get_item_text(index); controller.save_preferences())
	column.add_child(quality)
	toggle("Head bob",controller.main.player.head_bob,func(value: bool): controller.main.player.head_bob=value; controller.save_preferences())
	toggle("Reduced camera shake",controller.reduced_shake,func(value: bool): controller.reduced_shake=value; controller.save_preferences())
	toggle("Reduced flashing",controller.main.player.reduced_flashing,func(value: bool): controller.main.player.reduced_flashing=value; controller.main.hospital.get_node("Lighting").reduced_flashing=value; controller.save_preferences())
	toggle("Subtitles",controller.subtitles,func(value: bool): controller.subtitles=value; controller.save_preferences())
	toggle("Reduced scare intensity",controller.get_meta("reduced_scares",false),func(value: bool): controller.set_meta("reduced_scares",value); controller.save_preferences())
	toggle("Optional contextual hints",controller.hints,func(value: bool): controller.hints=value; controller.save_preferences())
	label("PLAYER GUIDANCE",18)
	var guidance := OptionButton.new()
	for id in ["Story","Normal","Nightmare"]: guidance.add_item(id)
	guidance.selected=["Story","Normal","Nightmare"].find(controller.guidance_mode)
	guidance.item_selected.connect(func(index: int):
		controller.guidance_mode=guidance.get_item_text(index)
		if controller.guidance_mode=="Story": controller.route_enabled=true; controller.markers_enabled=true; controller.map_detail="Full"
		elif controller.guidance_mode=="Nightmare": controller.route_enabled=false; controller.markers_enabled=false; controller.map_detail="Minimal"
		else: controller.route_enabled=true; controller.markers_enabled=true; controller.map_detail="Explored"
		controller.save_preferences(); controller.main.navigation_guide.apply_preferences())
	column.add_child(guidance)
	toggle("Show route by default",controller.route_enabled,func(value: bool): controller.route_enabled=value; controller.save_preferences(); controller.main.navigation_guide.apply_preferences())
	toggle("Destination marker",controller.markers_enabled,func(value: bool): controller.markers_enabled=value; controller.save_preferences(); controller.main.navigation_guide.apply_preferences())
	label("Map detail",16)
	var map_detail := OptionButton.new()
	for id in ["Full","Explored","Minimal"]: map_detail.add_item(id)
	map_detail.selected=["Full","Explored","Minimal"].find(controller.map_detail)
	map_detail.item_selected.connect(func(index: int): controller.map_detail=map_detail.get_item_text(index); controller.save_preferences())
	column.add_child(map_detail)
	label("H route  /  M map  /  J next hint. The exact solution appears only after requesting the strongest hint.",14)
	button("Fullscreen",func():
		if OS.has_feature("web"): JavaScriptBridge.eval("document.getElementById('fullscreen').click()")
		else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN))
	button("Back",home)

func _input(event: InputEvent) -> void:
	if panel.visible and page!="home" and event.is_action_pressed("pause"):
		home(); get_viewport().set_input_as_handled()
func _process(delta: float) -> void:
	clock+=delta
	panel.self_modulate=Color(0.97+sin(clock*0.35)*0.03,1,1,1)
	var size := get_viewport().get_visible_rect().size
	var width := minf(540,size.x-40)
	panel.offset_left=(size.x-width)*0.5; panel.offset_right=-(size.x-width)*0.5
	panel.offset_top=24; panel.offset_bottom=-24
	subtitle.visible=controller.main.player.active
