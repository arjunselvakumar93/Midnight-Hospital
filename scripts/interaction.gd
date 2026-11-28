extends Node
## Reusable short-range ray interaction. Walls occlude prompts naturally.
var player: CharacterBody3D
var target: Node
var message := ""
var remaining := 0.0
var prompt_label: Label

func _physics_process(delta: float) -> void:
	if not player.active:
		prompt_label.text = ""
		return
	remaining = maxf(0,remaining-delta)
	if player.hidden:
		target = player.hiding_spot
		prompt_label.text = "[E] Leave hiding place"
		return
	var camera: Camera3D = player.camera
	var query := PhysicsRayQueryParameters3D.create(camera.global_position,camera.global_position-camera.global_basis.z*2.6,1,[player.get_rid()])
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	target = null
	if not hit.is_empty():
		var candidate: Node = hit.collider
		while candidate and candidate != get_tree().current_scene:
			if candidate.has_method("interact") and candidate.has_method("prompt"):
				target = candidate
				break
			candidate = candidate.get_parent()
	prompt_label.text = message if remaining > 0 else (target.prompt() if is_instance_valid(target) else "")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and player.active and is_instance_valid(target):
		message = target.interact()
		remaining = 2.5 if not message.is_empty() else 0.0
