extends Node3D
## Procedural 3D model for The Hollow Nurse ghost
## Creates a recognizable female nurse silhouette with procedural meshes

var head_mesh: MeshInstance3D
var body_mesh: MeshInstance3D
var arm_left: MeshInstance3D
var arm_right: MeshInstance3D
var material_ghost: StandardMaterial3D

func _ready() -> void:
	create_ghost_material()
	build_body()

func create_ghost_material() -> void:
	material_ghost = StandardMaterial3D.new()
	material_ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material_ghost.albedo_color = Color(0.95, 0.95, 1.0, 0.75)
	material_ghost.emission_enabled = true
	material_ghost.emission = Color(0.3, 0.3, 0.5)
	material_ghost.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material_ghost.cull_mode = BaseMaterial3D.CULL_DISABLED

func build_body() -> void:
	# Body (torso + dress)
	body_mesh = MeshInstance3D.new()
	var body_capsule = CapsuleMesh.new()
	body_capsule.height = 1.4
	body_capsule.radius = 0.25
	body_mesh.mesh = body_capsule
	body_mesh.set_surface_override_material(0, material_ghost)
	body_mesh.position.y = 0.0
	add_child(body_mesh)

	# Head
	head_mesh = MeshInstance3D.new()
	var head_sphere = SphereMesh.new()
	head_sphere.radius = 0.18
	head_sphere.height = 0.36
	head_mesh.mesh = head_sphere
	head_mesh.set_surface_override_material(0, material_ghost)
	head_mesh.position.y = 0.9
	add_child(head_mesh)

	# Left arm
	arm_left = MeshInstance3D.new()
	var arm_capsule = CapsuleMesh.new()
	arm_capsule.height = 0.8
	arm_capsule.radius = 0.08
	arm_left.mesh = arm_capsule
	arm_left.set_surface_override_material(0, material_ghost)
	arm_left.position = Vector3(-0.35, 0.5, 0)
	arm_left.rotation.z = PI / 4
	add_child(arm_left)

	# Right arm
	arm_right = MeshInstance3D.new()
	arm_right.mesh = arm_capsule
	arm_right.set_surface_override_material(0, material_ghost)
	arm_right.position = Vector3(0.35, 0.5, 0)
	arm_right.rotation.z = -PI / 4
	add_child(arm_right)

	# Add dark eyes effect to head
	var eye_material = StandardMaterial3D.new()
	eye_material.albedo_color = Color(0, 0, 0, 1)
	eye_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Left eye
	var eye_left = MeshInstance3D.new()
	var eye_sphere = SphereMesh.new()
	eye_sphere.radius = 0.05
	eye_left.mesh = eye_sphere
	eye_left.set_surface_override_material(0, eye_material)
	eye_left.position = head_mesh.position + Vector3(-0.06, 0.05, 0.16)
	add_child(eye_left)

	# Right eye
	var eye_right = MeshInstance3D.new()
	eye_right.mesh = eye_sphere
	eye_right.set_surface_override_material(0, eye_material)
	eye_right.position = head_mesh.position + Vector3(0.06, 0.05, 0.16)
	add_child(eye_right)

func animate_float(delta: float, time: float) -> void:
	# Floating motion
	position.y += sin(time * 0.5) * 0.001

func animate_head_turn(delta: float, target_angle: float) -> void:
	# Slow head turning
	var current_rotation = head_mesh.rotation.y
	head_mesh.rotation.y = lerp(current_rotation, target_angle, delta * 0.3)

func trigger_unnatural_pose() -> void:
	# Bent neck pose
	head_mesh.rotation.x = PI / 6
	arm_left.rotation.z = PI / 2 + 0.3
	arm_right.rotation.z = -PI / 2 - 0.3

func reset_pose() -> void:
	head_mesh.rotation.x = 0
	head_mesh.rotation.y = 0
	arm_left.rotation.z = PI / 4
	arm_right.rotation.z = -PI / 4

func vanish() -> void:
	var tween = create_tween()
	tween.tween_method(_set_ghost_alpha, material_ghost.albedo_color.a, 0.0, 1.0)

func manifest() -> void:
	_set_ghost_alpha(0.0)
	var tween = create_tween()
	tween.tween_method(_set_ghost_alpha, 0.0, 0.75, 0.5)

func _set_ghost_alpha(alpha: float) -> void:
	if not is_instance_valid(material_ghost):
		return
	var color := material_ghost.albedo_color
	color.a = clampf(alpha, 0.0, 1.0)
	material_ghost.albedo_color = color
