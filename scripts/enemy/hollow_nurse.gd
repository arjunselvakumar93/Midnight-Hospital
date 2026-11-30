extends Node3D
## The Hollow Nurse - Supernatural ghost entity for v1.1.0
## Different from physical enemies: observes, manifests, whispers, misleads

const HollowNurseModel = preload("res://scripts/enemy/hollow_nurse_model.gd")
var main: Node
var player: Node3D
var can_manifest := true
var manifestation_cooldown := 15.0
var current_state := "dormant"
var manifestations := 0
var max_manifestations_per_session := 7
var model: Node3D
var time_alive := 0.0

# Ghost appearance states
var is_visible := false
var appears_in_viewport := false

func _ready() -> void:
	name = "HollowNurse"

	# Get main node safely
	var root = get_tree()
	if not root or not root.root or root.root.get_child_count() == 0:
		push_error("HollowNurse: Unable to access main node")
		return

	main = root.root.get_child(0)
	player = main.player if main and "player" in main else null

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
	# Ghost activates when player enters horror-appropriate context
	if distance < 20.0 and can_manifest and manifestations < max_manifestations_per_session:
		if randf() < 0.3:  # 30% chance per frame when in range
			manifest()

func manifest() -> void:
	current_state = "manifesting"
	manifestations += 1
	is_visible = true
	can_manifest = false

	# Appear suddenly at calculated position
	var target_pos = calculate_manifest_position()
	global_position = target_pos

	if model and is_instance_valid(model):
		model.visible = true
		if model.get_child_count() > 0:
			var visual = model.get_child(0)
			if visual and visual.has_method("manifest"):
				visual.manifest()

	# Brief appearance
	await get_tree().create_timer(2.0).timeout

	# Vanish if player approaches
	if is_instance_valid(player) and player.global_position.distance_to(global_position) > 5.0:
		disappear()

	current_state = "dormant"
	await get_tree().create_timer(manifestation_cooldown).timeout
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
	is_visible = false
	if model and is_instance_valid(model) and model.get_child_count() > 0:
		var visual = model.get_child(0)
		if visual and visual.has_method("vanish"):
			visual.vanish()
			await get_tree().create_timer(1.0).timeout
	if model and is_instance_valid(model):
		model.visible = false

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

	var whisper = whispers[randi() % whispers.size()]
	emit_whisper(whisper)

	await get_tree().create_timer(randf_range(5.0, 10.0)).timeout
	current_state = "observing"

func emit_whisper(text: String) -> void:
	# Create audio and subtitle for whisper
	var audio = AudioStreamPlayer3D.new()
	audio.bus = "Enemy"  # Use existing enemy audio bus
	add_child(audio)

	# Subtitle
	print("[Ghost whispers: %s]" % text)

	await get_tree().create_timer(2.0).timeout
	audio.queue_free()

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
