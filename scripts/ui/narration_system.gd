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
var queue_revision := 0
var current_voice: Node

const CLIP_DIRECTORY := "res://res/assets/audio/narration/"

# Voice profiles
var narrator_pitch := 1.0
var ghost_pitch := 0.85

func _ready() -> void:
	name = "NarrationSystem"
	add_to_group("ui")

func _process(delta: float) -> void:
	if subtitle_duration > 0:
		subtitle_duration -= delta

func queue_narration(text: String, voice: String = "narrator", duration: float = 0.0, clip_id: String = "", spatial_source: Node3D = null) -> void:
	if not enabled:
		return

	narration_queue.append({
		"text": text,
		"voice": voice,
		"duration": duration,
		"clip_id": clip_id,
		"spatial_source": spatial_source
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
	var clip_id: String = narration.get("clip_id", "")
	var spatial_source: Node3D = narration.get("spatial_source")

	# Calculate duration from text if not provided
	if duration <= 0:
		duration = maxf(2.0, text.length() / 30.0)

	current_narration = text
	narration_started.emit(text)
	subtitle_changed.emit(text)
	subtitle_duration = duration

	# Play voice audio based on voice type
	play_voice(clip_id, voice, spatial_source)

	# Wait for narration to complete
	var revision := queue_revision
	await get_tree().create_timer(duration).timeout
	if revision != queue_revision:
		return
	if is_instance_valid(current_voice) and current_voice is AudioStreamPlayer3D:
		current_voice.stop()
		current_voice.queue_free()
	current_voice = null

	# Clear subtitle
	subtitle_changed.emit("")

	# Play next in queue
	play_next_narration()

func resolve_clip(clip_id: String) -> String:
	if not clip_id.is_valid_filename():
		return ""
	var path := CLIP_DIRECTORY + clip_id + ".wav"
	return path if ResourceLoader.exists(path) else ""

func play_voice(clip_id: String, voice: String, spatial_source: Node3D = null) -> void:
	var audio_file := resolve_clip(clip_id)
	if audio_file.is_empty():
		return
	var stream := ResourceLoader.load(audio_file) as AudioStream
	if not stream:
		return
	if is_instance_valid(spatial_source):
		var spatial_voice := AudioStreamPlayer3D.new()
		spatial_voice.name = "NarratedWhisper"
		spatial_voice.bus = "Dialogue"
		spatial_voice.max_distance = 18.0
		spatial_voice.unit_size = 3.0
		spatial_voice.volume_db = -12.0
		spatial_voice.pitch_scale = narrator_pitch if voice == "narrator" else ghost_pitch
		spatial_voice.stream = stream
		spatial_source.add_child(spatial_voice)
		spatial_voice.play()
		current_voice = spatial_voice
		return
	if not is_instance_valid(feedback) or not is_instance_valid(feedback.voice):
		return
	feedback.voice.stream = stream
	feedback.voice.bus = "Dialogue"
	feedback.voice.pitch_scale = narrator_pitch if voice == "narrator" else ghost_pitch
	feedback.voice.play()
	current_voice = feedback.voice

func skip_current_narration() -> void:
	if is_playing:
		queue_revision += 1
		subtitle_changed.emit("")
		is_playing = false
		narration_queue.clear()
		if is_instance_valid(current_voice) and current_voice is AudioStreamPlayer3D:
			current_voice.stop()
			current_voice.queue_free()
		elif is_instance_valid(current_voice) and current_voice is AudioStreamPlayer:
			current_voice.stop()
		narration_finished.emit()
	current_voice = null

func clear_queue() -> void:
	narration_queue.clear()

func set_enabled(value: bool) -> void:
	enabled = value
	if not enabled and is_playing:
		skip_current_narration()

func get_subtitle() -> String:
	return current_narration if subtitle_duration > 0 else ""
