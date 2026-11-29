extends Node3D
## A hinge whose proposed collision volume is checked before each angular step.
@export var display_name := "Door"
@export var locked := false
@export var lock_reason := "Access authorization required"
@export var open_angle := -90.0
@export var width := 1.5
var target_angle := 0.0
var leaf: AnimatableBody3D
var paused := false
@export var required_key := ""
@export var required_flag := ""
var game: Node

func _ready() -> void:
	leaf = get_node("Leaf")
	add_to_group("doors")

func prompt() -> String:
	if locked:
		return "[E] %s - LOCKED" % display_name
	return "[E] %s %s" % ["Close" if absf(target_angle) > 0.1 else "Open", display_name]

func interact(actor: Node = null) -> String:
	if game:
		if name == "Mainentrance":
			game.flags.entrance_checked = true
		if locked and not required_key.is_empty() and game.inventory.count(required_key)>0:
			locked = false
			game.flags.security_open = true
		if locked and not required_flag.is_empty() and game.flags.get(required_flag,false):
			locked = false
	if locked:
		return lock_reason
	target_angle = 0.0 if absf(target_angle) > 0.1 else deg_to_rad(open_angle)
	if game and game.noise:
		game.noise.emit_noise(global_position,5.0,"door",actor)
	return ""

func set_locked(value: bool) -> void:
	locked = value

func reset() -> void:
	target_angle = 0.0
	leaf.rotation.y = 0.0

func _physics_process(delta: float) -> void:
	if paused or is_equal_approx(leaf.rotation.y,target_angle):
		return
	var next := move_toward(leaf.rotation.y,target_angle,delta * 1.3)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = $Leaf/Collision.shape
	var proposed := Transform3D(Basis(Vector3.UP,next),Vector3.ZERO)
	query.transform = global_transform * proposed * $Leaf/Collision.transform
	query.collision_mask = 6
	# A slightly enlarged test shape keeps the moving slab clear of the capsule.
	query.margin = 0.09
	if get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
		if game and absf(next)<0.01 and absf(leaf.rotation.y)>=0.01:
			game.feedback.play_at("close",global_position,"Sound effects",-27)
		leaf.rotation.y = next
