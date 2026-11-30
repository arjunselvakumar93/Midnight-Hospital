extends CanvasLayer
## v1.1.0 Story Journal Menu UI
## Accessible from pause menu, displays discovered story information

var game: Node
var journal: Node
var is_visible := false
var current_view := "overview"  # overview, documents, characters, evidence
var selected_index := 0

var root: Control
var panel: PanelContainer
var content: VBoxContainer
var title_label: Label
var close_button: Button

func _ready() -> void:
	name = "JournalMenu"
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Create UI structure
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	# Semi-transparent background
	var background = ColorRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0, 0, 0, 0.6)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(background)

	# Main panel
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 600)
	panel.theme = create_theme()
	center.add_child(panel)
	get_viewport().size_changed.connect(_fit_panel)
	_fit_panel()

	# Content
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	# Title
	title_label = Label.new()
	title_label.text = "STORY SO FAR"
	title_label.add_theme_font_size_override("font_size", 24)
	title_label.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(title_label)

	# Navigation buttons
	var nav_hbox = HBoxContainer.new()
	nav_hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(nav_hbox)

	var views = [
		{"name": "Overview", "view": "overview"},
		{"name": "Documents", "view": "documents"},
		{"name": "Characters", "view": "characters"},
		{"name": "Evidence", "view": "evidence"},
	]

	for view_data in views:
		var btn = Button.new()
		btn.text = view_data["name"]
		btn.pressed.connect(func(): set_view(view_data["view"]))
		nav_hbox.add_child(btn)

	# Content area
	var content_scroll := ScrollContainer.new()
	content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(content_scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_scroll.add_child(content)

	# Close button
	close_button = Button.new()
	close_button.text = "CLOSE JOURNAL"
	close_button.pressed.connect(close_journal)
	vbox.add_child(close_button)

	hide()

func _fit_panel() -> void:
	if not is_instance_valid(panel):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	panel.custom_minimum_size = Vector2(
		maxf(280.0, minf(900.0, viewport_size.x - 48.0)),
		maxf(240.0, minf(600.0, viewport_size.y - 48.0))
	)

func create_theme() -> Theme:
	var theme = Theme.new()
	theme.default_font_size = 16

	var box = StyleBoxFlat.new()
	box.bg_color = Color(0.025, 0.045, 0.046, 0.95)
	box.border_color = Color(0.24, 0.4, 0.36)
	box.set_border_width_all(2)
	box.set_content_margin_all(20)
	theme.set_stylebox("panel", "PanelContainer", box)

	var button = StyleBoxFlat.new()
	button.bg_color = Color(0.1, 0.19, 0.18, 0.95)
	button.border_color = Color(0.35, 0.5, 0.44)
	button.set_border_width_all(1)
	button.set_content_margin_all(10)
	theme.set_stylebox("normal", "Button", button)

	return theme

func set_view(view_name: String) -> void:
	current_view = view_name
	refresh_content()

func refresh_content() -> void:
	# Clear previous content
	for child in content.get_children():
		child.queue_free()

	match current_view:
		"overview":
			show_overview()
		"documents":
			show_documents()
		"characters":
			show_characters()
		"evidence":
			show_evidence()

func show_overview() -> void:
	var label = Label.new()
	label.text = "Chapter %d: %s\n\n%s\n\nCurrent Objective:\n%s" % [
		journal.current_chapter,
		get_chapter_name(journal.current_chapter),
		journal.get_chapter_summary(),
		get_current_objective()
	]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color.WHITE)
	content.add_child(label)

func show_documents() -> void:
	if journal.discovered_documents.is_empty():
		var label = Label.new()
		label.text = "No documents discovered yet."
		label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		content.add_child(label)
		return

	for doc_id in journal.discovered_documents.keys():
		var doc = journal.discovered_documents[doc_id]
		var doc_label = Label.new()
		doc_label.text = "%s:\n%s" % [doc["title"], doc["summary"]]
		doc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		doc_label.add_theme_color_override("font_color", Color.WHITE)
		content.add_child(doc_label)

		var sep = HSeparator.new()
		content.add_child(sep)

func show_characters() -> void:
	if journal.character_notes.is_empty():
		var label = Label.new()
		label.text = "No characters discovered yet."
		label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		content.add_child(label)
		return

	for character in journal.character_notes.keys():
		var char_label = Label.new()
		char_label.text = "%s: %s" % [character, journal.character_notes[character]]
		char_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		char_label.add_theme_color_override("font_color", Color.WHITE)
		content.add_child(char_label)

func show_evidence() -> void:
	if journal.evidence_collected.is_empty():
		var label = Label.new()
		label.text = "No evidence collected yet."
		label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		content.add_child(label)
		return

	for evidence in journal.evidence_collected:
		var ev_label = Label.new()
		ev_label.text = "✓ %s" % evidence
		ev_label.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
		content.add_child(ev_label)

func open_journal() -> void:
	if not is_visible:
		is_visible = true
		refresh_content()
		show()

func close_journal() -> void:
	if is_visible:
		is_visible = false
		hide()

func get_chapter_name(chapter: int) -> String:
	var names = {
		1: "The Awakening",
		2: "The Surgery",
		3: "The Forgotten",
		4: "Project Midnight",
		5: "Before Sunrise"
	}
	return names.get(chapter, "Unknown")

func get_current_objective() -> String:
	if game and game.session and game.session.objective_guide:
		return game.session.objective_guide.get_current_objective()
	return "Unknown"

func _input(event: InputEvent) -> void:
	if not is_visible:
		return

	if event.is_action_pressed("pause") or event.is_action_pressed("inventory"):
		close_journal()
		get_viewport().set_input_as_handled()
