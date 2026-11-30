extends CanvasLayer
## One modal owner prevents walking behind inventory/documents/keypads.
const Catalog = preload("res://scripts/gameplay/catalog.gd")
var game: Node
var panel: PanelContainer
var column: VBoxContainer
var mode := ""
var code_entry: LineEdit
var keypad_status: Label
var return_inventory := false
var overlay: ColorRect

func _ready() -> void:
	layer = 3
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(650,540)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.045,0.047,0.97)
	style.border_color = Color(0.25,0.4,0.37)
	style.set_border_width_all(1)
	style.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel",style)
	center.add_child(panel)
	column = VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	var modal_scroll := ScrollContainer.new()
	modal_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(modal_scroll)
	column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	modal_scroll.add_child(column)
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.color = Color(0.5,0.02,0.02,0)
	add_child(overlay)
	panel.hide()

func _process(_delta: float) -> void:
	if not game.ended: overlay.color.a = clampf((35-game.main.player.health)/160,0,0.2)
	var size := get_viewport().get_visible_rect().size
	panel.custom_minimum_size=Vector2(minf(650,size.x-32),minf(540,size.y-32))

func _input(event: InputEvent) -> void:
	if game.main.mvp and game.main.mvp.intro_active:
		return
	if event.is_action_pressed("inventory") and game.main.started and not game.ended:
		if mode.is_empty() and not game.main.player.active:
			return
		if game.main.player.hidden:
			game.notify("Leave hiding before opening inventory.")
			get_viewport().set_input_as_handled()
			return
		if mode.is_empty():
			inventory()
		else:
			close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause") and not mode.is_empty() and not game.ended:
		close()
		get_viewport().set_input_as_handled()

func clear(title: String, new_mode: String) -> void:
	column.get_parent().scroll_vertical=0
	if game.feedback: game.feedback.interface_cue()
	for node in column.get_children():
		column.remove_child(node)
		node.queue_free()
	mode = new_mode
	game.main.set_simulation(false)
	game.main.menu.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	panel.show()
	label(title,26)

func label(words: String, font_size: int = 18, parent: Node = null) -> Label:
	var node := Label.new()
	node.text = words
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size",font_size)
	(parent if parent else column).add_child(node)
	return node

func button(words: String, callback: Callable, parent: Node = null) -> Button:
	var node := Button.new()
	node.text = words
	node.custom_minimum_size.y = 34
	node.pressed.connect(func(): game.feedback.interface_cue(); callback.call())
	(parent if parent else column).add_child(node)
	return node

func close() -> void:
	if game.ended:
		return
	mode = ""
	panel.hide()
	game.main.resume()

func inventory() -> void:
	clear("PERSONAL EFFECTS", "inventory")
	label("Select a record to read, or a supply to use. Quest items are retained.",16)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(590,330)
	column.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for id in game.inventory.contents:
		var data := Catalog.definition(id)
		button("[%s]  %s  x%d" % [data.icon,data.name,game.inventory.count(id)],func(): select_item(id),list)
	if game.inventory.contents.is_empty():
		label("Nothing collected yet.",18,list)
	button("Return [Tab / Esc]",close)

func select_item(id: String) -> void:
	if Catalog.is_document(id):
		document(id,true)
		return
	var data := Catalog.definition(id)
	clear(data.name.to_upper(),"item")
	label(data.description)
	if id in ["battery","medkit"]:
		button("Use supply",func():
			var used: bool = game.inventory.use(id,game.main.player)
			game.notify("Supply used." if used else "No replacement needed.")
			game.feedback.cue(used)
			inventory())
	button("Back to inventory",inventory)

func document(id: String, from_inventory: bool = false) -> void:
	var source := Catalog.document(id)
	var summary := preload("res://scripts/ui/document_summaries.gd").new().get_summary(id)
	clear(source.name.to_upper(),"document")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(590,350)
	column.add_child(scroll)
	var body := label("SUMMARY\n" + summary.summary + "\n\nFULL RECORD\n" + source.text,18,scroll)
	body.custom_minimum_size.x = 570
	button("Back to inventory" if from_inventory else "Close record [Esc]",inventory if from_inventory else close)

func keypad() -> void:
	clear("WARD 103 / LOCAL SECURITY", "keypad")
	label("Four-digit transfer authorization",18)
	code_entry = LineEdit.new()
	code_entry.max_length = 4
	code_entry.placeholder_text = "----"
	code_entry.secret = true
	code_entry.text_changed.connect(func(_text: String): game.feedback.interface_cue("keypad"))
	code_entry.text_submitted.connect(func(_value: String): submit_code())
	column.add_child(code_entry)
	keypad_status = label("",18)
	var grid := GridContainer.new()
	grid.columns = 3
	column.add_child(grid)
	for digit in ["1","2","3","4","5","6","7","8","9","0"]:
		var key: String = digit
		button(key,func(): code_entry.text = (code_entry.text+key).left(4); game.feedback.interface_cue("keypad"),grid)
	button("Clear",func(): code_entry.clear(),grid)
	button("Confirm",submit_code,grid)
	button("Leave keypad [Esc]",close)
	code_entry.grab_focus()

func submit_code() -> void:
	var accepted: bool = game.submit_code(code_entry.text)
	keypad_status.text = "ACCESS GRANTED / door released" if accepted else "ACCESS DENIED / verify transfer record"
	game.feedback.cue(accepted)
	if accepted:
		code_entry.editable = false

func legacy_outcome(victory: bool) -> void:
	clear("DAWN / YOU LEFT THE WARD" if victory else "THE WARD KEEPS YOU", "outcome")
	label("Some patients never left." if victory else "A second set of footsteps. Then nothing.",22)
	label("Time %02d:%02d   /   Records %d of %d\nItems recovered %d" % [int(game.elapsed)/60,int(game.elapsed)%60,game.inventory.documents_found(),game.document_total(),game.collected_total])
	button("Restart from reception",func(): panel.hide(); mode=""; game.main.restart())
	button("Return to menu",func(): panel.hide(); mode=""; game.main.restart(false))

func outcome(victory: bool) -> void:
	if not game.main.mvp:
		legacy_outcome(victory)
		return
	var run=game.main.mvp
	clear("DAWN / YOU LEFT THE WARD" if victory else "THE WARD KEEPS YOU","outcome")
	label("There is no one waiting outside." if victory else "Cause: "+game.main.player.last_damage_cause,20)
	label("Active run %02d:%02d   /   Records %d of %d\nScares encountered %d   /   Damage taken %d\nResources collected %d   /   Difficulty %s" % [int(game.elapsed)/60,int(game.elapsed)%60,game.inventory.documents_found(),game.document_total(),game.director.event_count,run.stats.damage,run.stats.resources,run.difficulty],18)
	var checkpoint=button("Restart checkpoint",func(): panel.hide(); mode=""; run.continue_game())
	checkpoint.disabled=not run.saves.available()
	button("Restart game",func(): panel.hide(); mode=""; run.begin_new(run.difficulty,false))
	button("Return to menu",func(): panel.hide(); mode=""; run.return_menu())
	overlay.color=Color(0.03,0.05,0.05,0.85) if victory else Color(0,0,0,0.9)
	create_tween().tween_property(overlay,"color:a",0.0,0.7)
	game.feedback.voice.bus="Music"
	game.feedback.interface_cue("drone" if victory else "heartbeat","Music")
