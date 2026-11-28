extends RefCounted
## Shared geometry builders. Decorative details use no physics shapes.
var palette = preload("res://scripts/materials.gd").new()
var meshes: Dictionary = {}

func box(parent: Node3D, label: String, p: Vector3, s: Vector3, kind: String, solid: bool = true) -> Node3D:
	var node: Node3D = StaticBody3D.new() if solid else Node3D.new()
	node.name = label
	node.position = p
	parent.add_child(node)
	var key := str(s)
	if not meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = s
		meshes[key] = mesh
	var visual := MeshInstance3D.new()
	visual.mesh = meshes[key]
	visual.material_override = palette.get_material(kind)
	node.add_child(visual)
	if solid:
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = s
		collider.shape = shape
		node.add_child(collider)
	return node

func rod(parent: Node3D, p: Vector3, radius: float, height: float, kind: String, rotation: Vector3 = Vector3.ZERO) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = palette.get_material(kind)
	visual.position = p
	visual.rotation = rotation
	parent.add_child(visual)

func text(parent: Node3D, words: String, p: Vector3, angle: float = 0, size: int = 32) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.position = p
	label.rotation.y = angle
	label.font_size = size
	label.pixel_size = 0.005
	label.modulate = Color("d1ded2")
	parent.add_child(label)
	return label

func group(parent: Node3D, label: String, p: Vector3, angle: float = 0) -> Node3D:
	var node := Node3D.new()
	node.name = label
	node.position = p
	node.rotation.y = angle
	parent.add_child(node)
	return node

func monitor(parent: Node3D, p: Vector3, angle: float = 0) -> void:
	var g := group(parent,"Monitor",p,angle)
	box(g,"Base",Vector3(0,0.03,0),Vector3(0.4,0.06,0.3),"black",false)
	box(g,"Stand",Vector3(0,0.2,0),Vector3(0.06,0.4,0.06),"metal",false)
	box(g,"Case",Vector3(0,0.43,0),Vector3(0.65,0.43,0.12),"black",false)
	box(g,"Screen",Vector3(0,0.43,0.067),Vector3(0.57,0.35,0.012),"screen",false)
	text(g,"NO SIGNAL\nMIDNIGHT / 00:00",Vector3(0,0.44,0.079),0,12)
	box(g,"Keyboard",Vector3(0,0.06,0.36),Vector3(0.5,0.035,0.19),"black",false)
	for i in range(7):
		box(g,"KeyRow",Vector3(-0.2+i*0.065,0.08,0.36),Vector3(0.035,0.006,0.13),"metal",false)

func cabinet(parent: Node3D, p: Vector3, angle: float = 0, height: float = 1.0) -> void:
	var g := group(parent,"Cabinet",p,angle)
	box(g,"CabinetBody",Vector3(0,height/2,0),Vector3(0.85,height,0.6),"wood")
	for y in range(3):
		box(g,"Drawer",Vector3(0,0.16+y*height/3,0.315),Vector3(0.78,height/3-0.035,0.04),"metal",false)
		box(g,"Handle",Vector3(0,0.16+y*height/3,0.36),Vector3(0.23,0.035,0.04),"rust",false)

func chair(parent: Node3D, p: Vector3, angle: float = 0) -> void:
	var g := group(parent,"Chair",p,angle)
	box(g,"Seat",Vector3(0,0.47,0),Vector3(0.6,0.12,0.6),"fabric")
	box(g,"Back",Vector3(0,0.84,-0.27),Vector3(0.6,0.65,0.09),"fabric")
	for x in [-0.24,0.24]:
		for z in [-0.23,0.23]:
			rod(g,Vector3(x,0.23,z),0.024,0.46,"metal")
		box(g,"Arm",Vector3(x,0.68,0),Vector3(0.045,0.05,0.55),"metal",false)

func papers(parent: Node3D, p: Vector3, count: int = 4) -> void:
	for i in range(count):
		var page := box(parent,"PatientRecord",p+Vector3(sin(i*3.1)*0.3,i*0.003,cos(i*2.7)*0.25),Vector3(0.21,0.002,0.3),"paper",false)
		page.rotation.y = i * 0.71
		for j in range(4):
			box(page,"RedactedLine",Vector3(0,0.003,-0.08+j*0.045),Vector3(0.14,0.002,0.008),"black",false)

func bed(parent: Node3D, p: Vector3, angle: float = 0) -> void:
	var g := group(parent,"HospitalBed",p,angle)
	box(g,"Frame",Vector3(0,0.52,0),Vector3(1.3,0.16,2.35),"metal")
	box(g,"Mattress",Vector3(0,0.72,0),Vector3(1.22,0.24,2.2),"linen")
	box(g,"Blanket",Vector3(0,0.855,0.36),Vector3(1.24,0.05,1.4),"fabric",false)
	box(g,"Pillow",Vector3(0,0.91,-0.78),Vector3(0.8,0.15,0.4),"linen",false)
	for z in [-1.1,1.1]:
		for x in [-0.58,0.58]:
			rod(g,Vector3(x,0.55,z),0.035,1.0,"metal")
			rod(g,Vector3(x,0.13,z),0.12,0.06,"black",Vector3(PI/2,0,0))
		box(g,"EndRail",Vector3(0,1.02,z),Vector3(1.25,0.055,0.06),"metal",false)
	for x in [-0.65,0.65]:
		box(g,"SafetyRail",Vector3(x,0.97,0),Vector3(0.045,0.045,1.5),"metal",false)
		for z in [-0.65,0,0.65]:
			rod(g,Vector3(x,0.78,z),0.018,0.4,"metal")

func iv(parent: Node3D, p: Vector3) -> void:
	var g := group(parent,"IVStand",p)
	rod(g,Vector3(0,1.0,0),0.024,2.0,"metal")
	for i in range(4):
		var arm := box(g,"Foot",Vector3(0,0.08,0),Vector3(0.65,0.045,0.04),"metal",false)
		arm.rotation.y = i*PI/4
	box(g,"Hook",Vector3(0,2,0),Vector3(0.45,0.03,0.03),"metal",false)
	box(g,"IVBag",Vector3(0.17,1.76,0),Vector3(0.15,0.29,0.06),"glass",false)
	rod(g,Vector3(0.17,1.15,0),0.005,0.95,"linen")

func trolley(parent: Node3D, p: Vector3, angle: float = 0) -> void:
	var g := group(parent,"MedicalTrolley",p,angle)
	for y in [0.24,0.88]:
		box(g,"Tray",Vector3(0,y,0),Vector3(1.05,0.07,0.55),"metal")
	for x in [-0.47,0.47]:
		for z in [-0.22,0.22]:
			rod(g,Vector3(x,0.5,z),0.025,0.9,"metal")
			rod(g,Vector3(x,0.09,z),0.09,0.05,"black",Vector3(PI/2,0,0))
	for i in range(4):
		rod(g,Vector3(-0.3+i*0.18,0.99,0),0.05,0.16,"linen")
	papers(g,Vector3(0.2,0.925,0.1),2)

func wheelchair(parent: Node3D, p: Vector3) -> void:
	var g := group(parent,"AbandonedWheelchair",p,-0.3)
	box(g,"Seat",Vector3(0,0.48,0),Vector3(0.6,0.08,0.6),"fabric")
	box(g,"Back",Vector3(0,0.84,-0.25),Vector3(0.6,0.65,0.07),"fabric")
	for x in [-0.4,0.4]:
		rod(g,Vector3(x,0.36,-0.1),0.35,0.065,"black",Vector3(0,0,PI/2))
		rod(g,Vector3(x*1.07,0.36,-0.1),0.28,0.025,"metal",Vector3(0,0,PI/2))
		rod(g,Vector3(x*0.8,0.1,0.5),0.1,0.05,"black",Vector3(0,0,PI/2))
		box(g,"ArmRest",Vector3(x,0.7,0),Vector3(0.08,0.06,0.55),"black",false)
		box(g,"FootRest",Vector3(x*0.7,0.18,0.65),Vector3(0.24,0.04,0.3),"metal",false)
