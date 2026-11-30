extends "res://scripts/enemy/patient.gd"
## Shared pursuit state machine with strongly reduced vision and attenuated sound perception.
var breath_clock := 0.0
var hearing_base := 2.2
func _ready() -> void:
	patrol_points=[Vector3(0,0,-33),Vector3(0,0,-25),Vector3(0,0,-17),Vector3(0,0,-9),Vector3(0,0,0),Vector3(-5.5,0,1),Vector3(5.5,0,-17),Vector3(5.5,0,-25)]
	vision_distance=4.2
	field_of_view=62.0
	hearing_multiplier=hearing_base
	detection_sensitivity=0.58
	patrol_speed=1.05
	chase_speed=3.55
	search_duration=8.0
	attack_damage=24.0
	attack_distance=1.2
	activation_message="A heavy shape turns toward the noise. Stay quiet; crouching softens your steps."
	activation_frequency=72.0
	super._ready()
	model.queue_free()
	model=preload("res://scripts/enemy/listener_model.gd").new()
	model.name="ListenerSilhouette"
	add_child(model)
	model.hide()
func reset() -> void:
	super.reset()
	breath_clock=0.0
func apply_difficulty_hearing(scale: float) -> void:
	hearing_multiplier=hearing_base*scale
func can_see_player() -> bool:
	return super.can_see_player()
func hear(at: Vector3,intensity: float,kind: String,source: Node=null) -> void:
	if state in ["Dormant","Chase","Attack"] or paused:return
	var loudness=intensity*hearing_multiplier*(1.2 if kind in ["machinery","door","hiding door"] else 1.0)
	super.hear(at,loudness,kind,source)
func step_sound() -> void:
	var player=game.feedback.play_at("footstep",global_position,"Enemy",-31)
	if player:player.pitch_scale=0.58
func on_state_changed(next: String) -> void:
	if next in ["Suspicious","Investigate","Search","Chase"] and is_inside_tree():
		game.feedback.play_at("breath",global_position,"Enemy",-37 if next!="Chase" else -32)
func _process(delta: float) -> void:
	if paused or state=="Dormant" or game.ended:return
	breath_clock+=delta
	if breath_clock>=3.1:
		breath_clock=0.0
		game.feedback.play_at("breath",global_position,"Enemy",-40 if state not in ["Chase","Search"] else -35)
