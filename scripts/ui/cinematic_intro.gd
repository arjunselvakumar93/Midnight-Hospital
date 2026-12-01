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
var intro_revision := 0

const CHAPTER_INTROS := {
	1: [
		"At midnight, the hospital's emergency signals suddenly went silent.",
		"Patients disappeared. Doctors never returned home. The authorities sealed the building.",
		"Behind its locked doors, Project Midnight continued.",
		"Years later, you wake inside the hospital with no memory of how you arrived.",
		"Something is still alive inside these walls.",
		"Find out what happened. And whatever you do, don't let it find you."
	],
	2: [
		"THE SURGICAL DEPARTMENT. You are below the ward in the hospital's sealed operating wing.",
		"The records say Subject 013 was still being treated after the hospital was evacuated.",
		"Find the sterile badge, stabilize both theatres, and release the stairwell."
	],
	3: [
		"THE UNDERGROUND MORGUE. The maintenance tunnel descends beneath the surgical floors.",
		"The intake books describe Subject 013 under two names, but one transfer appears in every record.",
		"Verify the intake, restore the generator, and reach the restricted lift."
	],
	4: [
		"PROJECT MIDNIGHT. The lift opens into a neural observation laboratory.",
		"An unapproved experiment linked the waking patient to an unresponsive body.",
		"Isolate the signal, recover the sealed audit, and decide what happens to the archive."
	],
	5: [
		"BEFORE SUNRISE. The service route has reached the hospital's upper exit.",
		"The experiment's records and original consent ledger can still expose what happened.",
		"Restore the lift, choose what leaves with you, and reach the surface."
	]
}

static func intro_lines(chapter: int) -> PackedStringArray:
	return PackedStringArray(CHAPTER_INTROS.get(chapter, []))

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
	intro_revision += 1
	var revision := intro_revision

	# Wait for initial fade in from mvp.gd (0.7s)
	await get_tree().create_timer(0.7).timeout

	if revision != intro_revision or not (mvp and main):
		return

	var chapter := int(main.get_meta("chapter_id", 1))
	var subtitles := intro_lines(chapter)

	# Display narrative subtitles with narration
	for index in range(subtitles.size()):
		var text: String = subtitles[index]
		if revision != intro_revision or not (is_instance_valid(mvp) and mvp.intro_active):
			return

		if is_instance_valid(mvp) and mvp.interface and is_instance_valid(mvp.interface) and mvp.interface.opening_caption:
			mvp.interface.opening_caption.text = text if mvp.subtitles else ""

		# Calculate duration based on text length
		var duration = maxf(3.0, text.length() / 34.0)

		# Queue narration if available
		if main and main.session and main.session.narration:
			main.session.narration.queue_narration(text, "narrator", duration)

		await get_tree().create_timer(duration).timeout
		if revision != intro_revision:
			return

	# Final subtitle
	if is_instance_valid(mvp) and mvp.intro_active and mvp.interface and is_instance_valid(mvp.interface) and mvp.interface.opening_caption:
		mvp.interface.opening_caption.text = "A breath. A machine. The hospital remembers." if mvp.subtitles else ""

	if revision == intro_revision:
		intro_complete.emit()

func cancel_intro() -> void:
	intro_revision += 1
	played = false
	intro_skipped = true
