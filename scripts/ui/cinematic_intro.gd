extends Node
## Cinematic story introduction for v1.1.0
## Shows gameplay-critical story context before gameplay begins
## Can be skipped by player

signal intro_complete
signal intro_skipped

var watched_cache_path := "user://intro_watched.json"
var main: Node
var played := false

func _ready() -> void:
	main = get_tree().root.get_child(0)
	if should_skip_intro():
		queue_free()
		return
	play_intro()

func should_skip_intro() -> bool:
	if main and main.session:
		return false  # Returning players watch intro again (optional - cache check below)
	var cache = load_watched_state()
	return cache.get("intro_watched", false) if cache else false

func load_watched_state() -> Dictionary:
	var file = FileAccess.open(watched_cache_path, FileAccess.READ)
	if file:
		return JSON.parse_string(file.get_as_text()) as Dictionary
	return {}

func save_watched_state() -> void:
	var cache = {"intro_watched": true}
	var json = JSON.stringify(cache)
	var file = FileAccess.open(watched_cache_path, FileAccess.WRITE)
	if file:
		file.store_string(json)

func play_intro() -> void:
	if played:
		return
	played = true

	var sequence = [
		{
			"type": "fade_in",
			"duration": 1.0,
			"color": Color.BLACK
		},
		{
			"type": "ambient_sound",
			"sound": "hospital_ambience",
			"duration": 3.0
		},
		{
			"type": "narration",
			"text": "At midnight, the hospital's emergency signals suddenly went silent.",
			"duration": 3.5
		},
		{
			"type": "narration",
			"text": "Patients disappeared. Doctors never returned home. The authorities sealed the building.",
			"duration": 4.0
		},
		{
			"type": "horror_sound",
			"duration": 1.5
		},
		{
			"type": "narration",
			"text": "Behind its locked doors, Project Midnight continued.",
			"duration": 3.5
		},
		{
			"type": "narration",
			"text": "Years later, you wake inside the hospital with no memory of how you arrived.",
			"duration": 4.0
		},
		{
			"type": "distortion_sound",
			"duration": 2.0
		},
		{
			"type": "narration",
			"text": "Something is still alive inside these walls.",
			"duration": 3.0
		},
		{
			"type": "narration",
			"text": "Find out what happened. And whatever you do, don't let it find you.",
			"duration": 5.0
		},
		{
			"type": "fade_out",
			"duration": 1.0
		}
	]

	for step in sequence:
		match step.get("type", ""):
			"narration":
				display_narration(step.get("text", ""), step.get("duration", 3.0))
			"ambient_sound":
				play_ambient_sound(step.get("sound", ""))
			"horror_sound":
				play_horror_accent()
			"distortion_sound":
				play_distortion()
			"fade_in":
				fade_in(step.get("duration", 1.0), step.get("color", Color.BLACK))
			"fade_out":
				fade_out(step.get("duration", 1.0))

		await get_tree().create_timer(step.get("duration", 1.0)).timeout

	save_watched_state()
	intro_complete.emit()

func display_narration(text: String, duration: float) -> void:
	# Create subtitle display
	var label = Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(1000, 100)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_font_size_override("font_size", 24)
	add_child(label)
	await get_tree().create_timer(duration).timeout
	label.queue_free()

func play_ambient_sound() -> void:
	# Hospital ambience
	var audio = AudioStreamPlayer.new()
	audio.bus = "Ambience"
	add_child(audio)
	await get_tree().create_timer(3.0).timeout
	audio.queue_free()

func play_horror_accent() -> void:
	# Subtle horror sting
	var audio = AudioStreamPlayer.new()
	audio.bus = "Sound effects"
	add_child(audio)
	await get_tree().create_timer(1.5).timeout
	audio.queue_free()

func play_distortion() -> void:
	# Psychological distortion sound
	var audio = AudioStreamPlayer.new()
	audio.bus = "Ambience"
	add_child(audio)
	await get_tree().create_timer(2.0).timeout
	audio.queue_free()

func fade_in(duration: float, color: Color) -> void:
	var rect = ColorRect.new()
	rect.color = color
	rect.anchor_right = 1.0
	rect.anchor_bottom = 1.0
	add_child(rect)

	var tween = create_tween()
	tween.tween_property(rect, "modulate", Color.TRANSPARENT, duration)

func fade_out(duration: float) -> void:
	var rect = ColorRect.new()
	rect.color = Color.TRANSPARENT
	rect.anchor_right = 1.0
	rect.anchor_bottom = 1.0
	add_child(rect)

	var tween = create_tween()
	tween.tween_property(rect, "modulate", Color.BLACK, duration)
