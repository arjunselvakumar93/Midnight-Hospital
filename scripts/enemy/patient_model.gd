extends Node3D
## Original articulated procedural character. All gait phases use actual travel speed.
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var torso: Node3D
var head: Node3D
var phase := 0.0
var clock := 0.0
var knees: Array[Node3D] = []
var wrists: Array[Node3D] = []
var elbows: Array[Node3D] = []
var previous_facing := 0.0
var p = preload("res://scripts/props.gd").new()
func _ready() -> void:
	torso = p.group(self,"BentTorso",Vector3(0,1.35,0))
	torso.rotation.x = 0.18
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
	p.rod(torso,Vector3(0,0.48,-0.1),0.07,0.28,"skin")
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
	p.rod(head,Vector3(0,0,-0.181),0.026,0.075,"skin")
	for side in [-1,1]:
		var leg := p.group(self,"Leg",Vector3(side*0.16,0.95,0))
		p.rod(leg,Vector3(0,-0.22,0),0.065,0.44,"skin")
		var shin := p.group(leg,"Shin",Vector3(0,-0.45,-0.025))
		p.rod(shin,Vector3(0,-0.19,0),0.047,0.43,"skin")
		rounded(shin,Vector3(0,-0.42,-0.065),Vector3(0.07,0.06,0.15),"skin")
		legs.append(leg)
		var arm := p.group(torso,"LongArm",Vector3(side*0.31,0.28,0))
		arm.rotation.z = side*0.08
		p.rod(arm,Vector3(0,-0.27,0),0.055,0.55,"skin")
		var elbow := p.group(arm,"Elbow",Vector3(0,-0.54,0))
		p.rod(elbow,Vector3(0,-0.17,-0.06),0.038,0.42,"skin")
		elbows.append(elbow)
		p.box(arm,"Hand",Vector3(0,-0.98,-0.07),Vector3(0.1,0.18,0.07),"linen",false)
		for finger in range(3):
			p.rod(arm,Vector3(-0.035+finger*0.035,-1.1,-0.07),0.009,0.13,"skin")
		arms.append(arm)
	# Rounded anatomical volumes soften joints without a heavyweight rig or textures.
	for side in [-1,1]:
		rounded(torso,Vector3(side*0.22,0.32,0),Vector3(0.13,0.16,0.2),"skin")
		rounded(head,Vector3(side*0.11,-0.045,-0.11),Vector3(0.035,0.065,0.035),"skin")
		rounded(head,Vector3(side*0.177,0.01,0),Vector3(0.018,0.045,0.02),"skin")
		var arm: Node3D = arms[0 if side==-1 else 1]
		var hand := p.group(arm.get_node("Elbow"),"ArticulatedWrist",Vector3(0,-0.42,-0.07))
		wrists.append(hand)
		rounded(hand,Vector3.ZERO,Vector3(0.065,0.11,0.045),"skin")
		for finger in range(4):
			var digit := p.group(hand,"Finger",Vector3(-0.048+finger*0.031,-0.07,0))
			digit.rotation.x=-0.22-finger*0.08
			rounded(digit,Vector3(0,-0.06,0),Vector3(0.014,0.075,0.014),"skin")
			rounded(digit,Vector3(0,-0.13,-0.018),Vector3(0.012,0.045,0.012),"skin")
		rounded(hand,Vector3(side*0.07,-0.025,-0.02),Vector3(0.025,0.07,0.02),"skin")
		var knee: Node3D = legs[0 if side==-1 else 1].get_node("Shin")
		rounded(knee,Vector3.ZERO,Vector3(0.07,0.09,0.07),"skin")
		knees.append(knee)
	rounded(head,Vector3(0,-0.135,-0.09),Vector3(0.085,0.04,0.065),"skin")
	for i in range(7):
		var fold := p.box(torso,"GownSeam",Vector3(-0.23+i*0.075,-0.05,-0.28),Vector3(0.007,0.64,0.008),"fabric",false)
		fold.rotation.z=sin(i)*0.08
	p.box(torso,"PatientWristBand",Vector3(0.31,-0.52,-0.06),Vector3(0.1,0.05,0.1),"paper",false)

func rounded(parent: Node3D, at: Vector3, dimensions: Vector3, material: String) -> void:
	var mesh := SphereMesh.new()
	mesh.radius=1; mesh.height=2; mesh.radial_segments=12; mesh.rings=6
	var part := MeshInstance3D.new()
	part.mesh=mesh; part.position=at; part.scale=dimensions
	part.material_override=p.palette.get_material(material)
	parent.add_child(part)
func animate(delta: float, state: String, speed: float, attack_phase: float) -> void:
	clock += delta
	phase += speed*delta*PI/(0.9 if speed<2 else 1.5)
	var stride := clampf(speed/2,0,1)
	for i in range(2):
		var wave := sin(phase+i*PI)*stride
		legs[i].rotation.x = lerp_angle(legs[i].rotation.x,wave*0.45,delta*12)
		var reach := sin(clampf(attack_phase,0,1)*PI)*1.8 if state == "Attack" else -wave*0.22
		arms[i].rotation.x = lerp_angle(arms[i].rotation.x,reach,delta*10)
	torso.position.y = 1.35 + absf(sin(phase))*stride*0.025
	head.rotation.z = sin(clock*0.65)*0.055
	head.rotation.y = sin(clock*0.9)*0.25 if state in ["Search","Suspicious","Idle"] else 0.0

	# Slow asymmetric breathing, listening and searching retain a coherent silhouette.
	torso.scale.z = 1.0+sin(clock*1.7)*0.018
	var turning := clampf(angle_difference(previous_facing,global_rotation.y)/maxf(delta,0.001)*0.02,-0.1,0.1)
	previous_facing=global_rotation.y
	torso.rotation.z = lerp_angle(torso.rotation.z,turning+sin(clock*0.7)*0.025,delta*3)
	torso.rotation.x=lerpf(torso.rotation.x,0.18+stride*0.08,delta*4)
	for i in range(wrists.size()):
		wrists[i].rotation.x=sin(clock*1.1+i)*0.09+(0.3 if state=="Attack" else 0.0)
		knees[i].rotation.x=maxf(0,-sin(phase+i*PI))*stride*0.5
		elbows[i].rotation.x=lerpf(elbows[i].rotation.x,-0.8 if state=="Attack" else -0.15+sin(phase+i*PI)*stride*0.1,delta*8)
		if sin(phase+i*PI)<0:
			legs[i].position.y=0.08+0.45*cos(legs[i].rotation.x)+0.42*cos(legs[i].rotation.x+knees[i].rotation.x)
		else: legs[i].position.y=0.95
