extends Node3D
## Original articulated procedural character. All gait phases use actual travel speed.
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var torso: Node3D
var head: Node3D
var phase := 0.0
var clock := 0.0
var p = preload("res://scripts/props.gd").new()
func _ready() -> void:
	torso = p.group(self,"BentTorso",Vector3(0,1.35,0))
	torso.rotation.x = 0.12
	var gown := SurfaceTool.new()
	gown.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Folded, uneven cloth hem rather than a regular cone edge.
	for i in range(32):
		var a := i*TAU/32
		var b := (i+1)*TAU/32
		var upper_a := Vector3(cos(a)*0.29,0.43,sin(a)*0.26)
		var upper_b := Vector3(cos(b)*0.29,0.43,sin(b)*0.26)
		var lower_a := Vector3(cos(a)*(0.38+sin(a*8)*0.015),-0.5+sin(a*3)*0.06+cos(a*11)*0.035,sin(a)*0.36)
		var lower_b := Vector3(cos(b)*(0.38+sin(b*8)*0.015),-0.5+sin(b*3)*0.06+cos(b*11)*0.035,sin(b)*0.36)
		for vertex in [upper_a,lower_a,lower_b,upper_a,lower_b,upper_b]:
			gown.add_vertex(vertex)
	gown.generate_normals()
	var cloth := MeshInstance3D.new()
	cloth.mesh = gown.commit()
	var cloth_material: StandardMaterial3D = p.palette.get_material("linen").duplicate()
	cloth_material.albedo_color = Color(0.6,0.65,0.58)
	cloth_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.material_override = cloth_material
	torso.add_child(cloth)
	for i in range(3):
		var tear := p.box(torso,"ClothTear",Vector3(-0.16+i*0.1,-0.3-i*0.04,-0.337),Vector3(0.018,0.17,0.006),"rust",false)
		tear.rotation.z = 0.2+i*0.18
	p.text(torso,"013",Vector3(0.1,0.16,-0.273),PI,15)
	p.rod(torso,Vector3(0,0.48,-0.1),0.07,0.28,"linen")
	head = p.group(torso,"Head",Vector3(0,0.69,-0.15))
	var skull := SphereMesh.new()
	skull.radius = 0.18
	skull.height = 0.48
	skull.radial_segments = 20
	skull.rings = 12
	var face := MeshInstance3D.new()
	face.mesh = skull
	face.material_override = p.palette.get_material("linen")
	head.add_child(face)
	head.rotation.z = -0.12
	for x in [-0.068,0.068]:
		var socket := MeshInstance3D.new()
		var eye := SphereMesh.new()
		eye.radius = 0.04
		eye.height = 0.05
		socket.mesh = eye
		socket.scale.z = 0.35
		socket.position = Vector3(x,0.05+x*0.12,-0.166)
		socket.material_override = p.palette.get_material("black")
		head.add_child(socket)
	p.box(head,"Mouth",Vector3(0,-0.1,-0.17),Vector3(0.06,0.025,0.012),"black",false)
	for i in range(4):
		p.box(head,"Suture",Vector3(-0.03+i*0.02,-0.101,-0.18),Vector3(0.004,0.043,0.005),"rust",false)
	p.rod(head,Vector3(0,0,-0.181),0.026,0.075,"linen")
	for side in [-1,1]:
		var leg := p.group(self,"Leg",Vector3(side*0.16,0.95,0))
		p.rod(leg,Vector3(0,-0.22,0),0.065,0.44,"linen")
		p.rod(leg,Vector3(0,-0.64,-0.025),0.047,0.43,"linen")
		p.box(leg,"BareFoot",Vector3(0,-0.87,-0.09),Vector3(0.13,0.1,0.27),"linen",false)
		legs.append(leg)
		var arm := p.group(torso,"LongArm",Vector3(side*0.31,0.28,0))
		arm.rotation.z = side*0.08
		p.rod(arm,Vector3(0,-0.27,0),0.055,0.55,"linen")
		p.rod(arm,Vector3(0,-0.71,-0.06),0.038,0.42,"linen")
		p.box(arm,"Hand",Vector3(0,-0.98,-0.07),Vector3(0.1,0.18,0.07),"linen",false)
		for finger in range(3):
			p.rod(arm,Vector3(-0.035+finger*0.035,-1.1,-0.07),0.009,0.13,"linen")
		arms.append(arm)
func animate(delta: float, state: String, speed: float, attack_phase: float) -> void:
	clock += delta
	phase += speed*delta*4.8
	var stride := clampf(speed/2,0,1)
	for i in range(2):
		var wave := sin(phase+i*PI)*stride
		legs[i].rotation.x = lerp_angle(legs[i].rotation.x,wave*0.45,delta*12)
		var reach := sin(clampf(attack_phase,0,1)*PI)*1.8 if state == "Attack" else -wave*0.22
		arms[i].rotation.x = lerp_angle(arms[i].rotation.x,reach,delta*10)
	torso.position.y = 1.35 + absf(sin(phase))*stride*0.025
	head.rotation.z = sin(clock*0.65)*0.055
	head.rotation.y = sin(clock*0.9)*0.25 if state in ["Search","Suspicious","Idle"] else 0.0
