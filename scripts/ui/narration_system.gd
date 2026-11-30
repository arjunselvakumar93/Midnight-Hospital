extends Node
## v1.1.0 Narration system with synchronized subtitles
## Supports queued narration, voice switching, and dialogue management

signal narration_started(text: String)
signal narration_finished
signal subtitle_changed(text: String)

var main: Node
var feedback: Node
var enabled := true
var current_narration := ""
var narration_queue := []
var is_playing := false
var subtitle_duration := 0.0

# Voice profiles
var narrator_pitch := 1.0
var ghost_pitch := 0.85

func _ready() -> void:
	name = "NarrationSystem"
	add_to_group("ui")

func _process(delta: float) -> void:
	if subtitle_duration > 0:
		subtitle_duration -= delta

func queue_narration(text: String, voice: String = "narrator", duration: float = 0.0) -> void:
	if not enabled:
		return

	narration_queue.append({
		"text": text,
		"voice": voice,
		"duration": duration
	})

	if not is_playing and narration_queue.size() == 1:
		play_next_narration()

func play_next_narration() -> void:
	if narration_queue.is_empty():
		is_playing = false
		narration_finished.emit()
		return

	is_playing = true
	var narration = narration_queue.pop_front()
	var text = narration["text"]
	var voice = narration["voice"]
	var duration = narration["duration"]

	# Calculate duration from text if not provided
	if duration <= 0:
		duration = maxf(2.0, text.length() / 30.0)

	current_narration = text
	narration_started.emit(text)
	subtitle_changed.emit(text)
	subtitle_duration = duration

	# Play voice audio based on voice type
	play_voice(text, voice, duration)

	# Wait for narration to complete
	await get_tree().create_timer(duration).timeout

	# Clear subtitle
	subtitle_changed.emit("")

	# Play next in queue
	play_next_narration()

func play_voice(text: String, voice: String, duration: float) -> void:
	if not feedback or not feedback.voice:
		return

	# Create a simple procedural voice sound
	var kind = "announcement" if voice == "narrator" else "whisper"
	var stream = feedback.synth(kind, false)

	if stream:
		feedback.voice.stream = stream
		feedback.voice.bus = "Dialogue"
		feedback.voice.pitch_scale = narrator_pitch if voice == "narrator" else ghost_pitch
		feedback.voice.play()

func skip_current_narration() -> void:
	if is_playing:
		subtitle_changed.emit("")
		is_playing = false
		narration_queue.clear()
		narration_finished.emit()

func clear_queue() -> void:
	narration_queue.clear()

func set_enabled(value: bool) -> void:
	enabled = value
	if not enabled and is_playing:
		skip_current_narration()

func get_subtitle() -> String:
	return current_narration if subtitle_duration > 0 else ""
