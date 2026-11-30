extends Node3D
## The Hollow Nurse - Supernatural ghost entity for v1.1.0
## Different from physical enemies: observes, manifests, whispers, misleads
## Supports 10 chapter-specific encounter designs

const HollowNurseModel = preload("res://scripts/enemy/hollow_nurse_model.gd")
var main: Node
var player: Node3D
var session: Node
var can_manifest := true
var manifestation_cooldown := 15.0
var current_state := "dormant"
var manifestations := 0
var max_manifestations_per_session := 10
var model: Node3D
var time_alive := 0.0
var chapter_id := 1

# Encounter tracking
var encounters_seen := []
var last_encounter_time := 0.0
var whisper_index := 0
var reset_generation := 0
var initial_transform := Transform3D.IDENTITY

# Ghost appearance states
var is_visible := false
var appears_in_viewport := false

# Encounter designs per chapter
var encounter_designs = {
	1: [
		{"type": "corridor_end", "location": Vector3(5, 1.5, -15), "duration": 2.0, "trigger_distance": 20.0},
		{"type": "window_watcher", "location": Vector3(-6, 2.0, -18), "duration": 2.5, "trigger_distance": 15.0},
		{"type": "room_observer", "location": Vector3(2, 1.5, -14), "duration": 2.0, "trigger_distance": 12.0},
	],
	2: [
		{"type": "surgical_light", "location": Vector3(0, 2.5, -5), "duration": 3.0, "trigger_distance": 18.0},
		{"type": "equipment_malfunction", "location": Vector3(1, 1.8, -6), "duration": 2.5, "trigger_distance": 16.0},
	],
	3: [
		{"type": "corridor_crossing", "location": Vector3(5, 1.5, -12), "duration": 2.0, "trigger_distance": 20.0},
		{"type": "cold_storage_whisper", "location": Vector3(-4, 1.5, -8), "duration": 2.5, "trigger_distance": 10.0},
	],
	4: [
		{"type": "observation_chamber", "location": Vector3(0, 2.0, -10), "duration": 3.0, "trigger_distance": 15.0},
		{"type": "memory_reveal", "location": Vector3(2, 1.5, -9), "duration": 2.5, "trigger_distance": 12.0},
	],
	5: [
		{"type": "final_encounter", "location": Vector3(0, 1.5, -20), "duration": 4.0, "trigger_distance": 25.0},
	],
}

func _ready() -> void:
	name = "HollowNurse"
	session = get_parent()
	if not is_instance_valid(main) and is_instance_valid(session):
		main = session.get("main")
	player = main.player if is_instance_valid(main) and "player" in main else null
	if not is_instance_valid(main) or not is_instance_valid(player):
		push_error("HollowNurse: Session did not provide a game and player")
		return

	# Get chapter ID
	chapter_id = int(main.get_meta("chapter_id", 1))
	initial_transform = transform

	# Create visual model
	model = Node3D.new()
	var visual = HollowNurseModel.new()
	model.add_child(visual)
	add_child(model)
	model.visible = false

	add_to_group("ghosts")

func _physics_process(delta: float) -> void:
	if not player or not is_instance_valid(player):
		return

	time_alive += delta

	# Update ghost animations
	if model and is_visible and model.get_child_count() > 0:
		var visual = model.get_child(0)
		if visual and visual.has_method("animate_float"):
			visual.animate_float(delta, time_alive)
			visual.animate_head_turn(delta, randf_range(-0.3, 0.3))

	var distance = global_position.distance_to(player.global_position)

	# State machine for ghost behavior
	match current_state:
		"dormant":
			check_activation(distance)
		"observing":
			observe_player(distance)
		"manifesting":
			manage_manifestation(delta)
		"watching":
			watch_from_distance(distance)
		"following":
			follow_player(distance)
		"whispering":
			whisper_to_player()

func check_activation(distance: float) -> void:
	# Ghost activates based on encounter designs for the current chapter
	if not can_manifest or manifestations >= max_manifestations_per_session:
		return
	var intensity := manifestation_probability()

	var chapter_encounters = encounter_designs.get(chapter_id, [])
	if chapter_encounters.is_empty():
		return

	# Pick a random encounter design that hasn't been used yet
	var available_encounters = []
	for i in range(chapter_encounters.size()):
		if i not in encounters_seen:
			available_encounters.append(i)

	if available_encounters.is_empty():
		return

	# Check if any available encounter should trigger
	for encounter_idx in available_encounters:
		var design = chapter_encounters[encounter_idx]
		var trigger_distance = design.get("trigger_distance", 20.0)

		if distance < trigger_distance and randf() < intensity:
			encounters_seen.append(encounter_idx)
			last_encounter_time = time_alive
			manifest_encounter(design)

func manifest() -> void:
	# Default manifestation without specific encounter design
	var target_pos = calculate_manifest_position()
	manifest_at(target_pos, 2.0, {})

func manifest_encounter(design: Dictionary) -> void:
	# Manifestation with specific encounter design
	var location: Vector3 = design.get("location", Vector3.ZERO)
	if is_instance_valid(player):
		var forward := -player.global_transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()
		var relative := location - player.global_position
		var ahead := relative.dot(forward)
		var lateral := (relative - forward * ahead).length()
		if ahead < 2.0 or ahead > 16.0 or lateral > maxf(3.0, ahead * 0.6):
			location = player.global_position + forward * 8.0
			location.y = player.global_position.y
	var duration = design.get("duration", 2.0)
	if is_instance_valid(main) and is_instance_valid(main.mvp) and bool(main.mvp.get_meta("reduced_scares", false)):
		duration = float(duration) * 0.5
	manifest_at(location, duration, design)

func manifestation_probability() -> float:
	if is_instance_valid(main) and is_instance_valid(main.mvp) and bool(main.mvp.get_meta("reduced_scares", false)):
		return 0.025
	return 0.1

func manifest_at(position: Vector3, duration: float, design: Dictionary) -> void:
	var generation := reset_generation
	current_state = "manifesting"
	manifestations += 1
	is_visible = true
	can_manifest = false

	# Position the ghost
	global_position = position

	if model and is_instance_valid(model):
		model.visible = true
		if model.get_child_count() > 0:
			var visual = model.get_child(0)
			if visual and visual.has_method("manifest"):
				visual.manifest()

	# Brief appearance with encounter-specific duration
	await get_tree().create_timer(duration).timeout
	if generation != reset_generation:
		return

	# Vanish if player approaches within 5m
	if is_instance_valid(player) and player.global_position.distance_to(global_position) > 5.0:
		disappear()

	current_state = "dormant"
	await get_tree().create_timer(manifestation_cooldown).timeout
	if generation != reset_generation:
		return
	can_manifest = true

func manage_manifestation(_delta: float) -> void:
	# Placeholder for manifestation state updates
	pass

func calculate_manifest_position() -> Vector3:
	# Appear in creepy locations
	var spawn_points = [
		player.global_position + Vector3(10.0, 0, -15.0),  # Corridor end
		player.global_position + Vector3(-8.0, 2.0, -8.0),  # Window height
		player.global_position + Vector3(0, -1.0, 10.0),    # Behind
	]

	return spawn_points[randi() % spawn_points.size()]

func disappear() -> void:
	var generation := reset_generation
	is_visible = false
	if model and is_instance_valid(model) and model.get_child_count() > 0:
		var visual = model.get_child(0)
		if visual and visual.has_method("vanish"):
			visual.vanish()
			await get_tree().create_timer(1.0).timeout
		if generation != reset_generation:
			return
	if model and is_instance_valid(model):
		model.visible = false

func reset() -> void:
	reset_generation += 1
	transform = initial_transform
	time_alive = 0.0
	current_state = "dormant"
	manifestations = 0
	encounters_seen.clear()
	last_encounter_time = 0.0
	whisper_index = 0
	can_manifest = true
	is_visible = false
	appears_in_viewport = false
	if is_instance_valid(model):
		model.visible = false
		if model.get_child_count() > 0 and model.get_child(0).has_method("_set_ghost_alpha"):
			model.get_child(0)._set_ghost_alpha(0.75)

func observe_player(_distance: float) -> void:
	# Ghost watches the player silently
	if randf() < 0.1:
		current_state = "watching"

func watch_from_distance(_distance: float) -> void:
	# Maintain distance and watch
	if randf() < 0.15:
		current_state = "whispering"

func follow_player(distance: float) -> void:
	# Slow supernatural pursuit
	if distance > 2.0:
		global_position = global_position.lerp(player.global_position + Vector3(5, 0, 5), 0.01)

func whisper_to_player() -> void:
	var generation := reset_generation
	# Whisper story clues or psychological messages
	var whispers = [
		"They... they hurt us...",
		"Why did you come back?",
		"The experiment never ended...",
		"Help me... please...",
		"Don't let it see you...",
		"The truth is locked away...",
		"I tried to stop it...",
	]

	var selected := randi() % whispers.size()
	var whisper: String = whispers[selected]
	emit_whisper(whisper, "ghost_%d" % (selected + 1))

	await get_tree().create_timer(randf_range(5.0, 10.0)).timeout
	if generation != reset_generation:
		return
	current_state = "observing"

func emit_whisper(text: String, clip_id: String = "") -> void:
	if is_instance_valid(session) and is_instance_valid(session.narration):
		session.narration.queue_narration(text, "ghost", 2.5, clip_id, self)

func trigger_hallucination() -> void:
	# Psychological effect - visual distortion
	if main and has_node("../TweenLibrary"):
		# Flash effect
		var viewport = get_viewport()
		var flash = ColorRect.new()
		flash.color = Color(1, 1, 1, 0.3)
		flash.anchor_right = 1.0
		flash.anchor_bottom = 1.0
		viewport.add_child(flash)

		await get_tree().create_timer(0.3).timeout
		flash.queue_free()

func reveal_memory(memory_text: String) -> void:
	# Display story memory triggered by ghost
	print("[Memory fragment: %s]" % memory_text)

	# This can be expanded to show actual cinematic memory sequences
	# For now, it triggers a notification

func respond_to_player_interaction() -> void:
	# If player gets too close to manifesting ghost
	current_state = "following"
	await get_tree().create_timer(3.0).timeout
	disappear()
	current_state = "dormant"
