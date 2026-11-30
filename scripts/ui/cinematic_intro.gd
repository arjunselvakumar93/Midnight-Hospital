extends Node
## Cinematic story introduction for v1.1.0
## Integrates with mvp.gd intro system for seamless gameplay intro
## Displays story context, manifests the Hollow Nurse, and hints at puzzles

signal intro_complete

var main: Node
var mvp: Node
var controller: Node
var played := false
var intro_skipped := false

func _ready() -> void:
	call_deferred("_initialize_intro")

func _initialize_intro() -> void:
	if is_instance_valid(main) and "mvp" in main:
		mvp = main.mvp
		controller = mvp

	# Only activate when new game intro is requested
	if mvp and mvp.intro_active:
		play_intro()

func play_intro() -> void:
	if played:
		return
	played = true

	# Wait for initial fade in from mvp.gd (0.7s)
	await get_tree().create_timer(0.7).timeout

	if not (mvp and main):
		return

	var subtitles = [
		"At midnight, the hospital's emergency signals suddenly went silent.",
		"Patients disappeared. Doctors never returned home. The authorities sealed the building.",
		"Behind its locked doors, Project Midnight continued.",
		"Years later, you wake inside the hospital with no memory of how you arrived.",
		"Something is still alive inside these walls.",
		"Find out what happened. And whatever you do, don't let it find you."
	]

	# Display narrative subtitles with narration
	for index in range(subtitles.size()):
		var text: String = subtitles[index]
		if not (is_instance_valid(mvp) and mvp.intro_active):
			return

		if is_instance_valid(mvp) and mvp.interface and is_instance_valid(mvp.interface) and mvp.interface.opening_caption:
			mvp.interface.opening_caption.text = text

		# Calculate duration based on text length
		var duration = maxf(2.5, text.length() / 30.0)

		# Queue narration if available
		if main and main.session and main.session.narration:
			main.session.narration.queue_narration(text, "narrator", duration, "intro_%d" % (index + 1))

		await get_tree().create_timer(duration).timeout

	# Final subtitle
	if is_instance_valid(mvp) and mvp.intro_active and mvp.interface and is_instance_valid(mvp.interface) and mvp.interface.opening_caption:
		mvp.interface.opening_caption.text = "A breath. A machine. A voice that has forgotten the time.\nYou are still in reception."

	intro_complete.emit()
