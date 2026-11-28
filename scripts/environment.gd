extends RefCounted
## Authoring-only layout builder. Output is scenes/hospital.tscn, editable in Godot.
var p = preload("res://scripts/props.gd").new()
var architecture: Node3D
var furniture: Node3D
var lighting: Node3D
var doors: Node3D
var door_scene: PackedScene

func build(root: Node3D) -> void:
	architecture = p.group(root,"Architecture",Vector3.ZERO)
	furniture = p.group(root,"Furniture",Vector3.ZERO)
	lighting = p.group(root,"Lighting",Vector3.ZERO)
	lighting.set_script(preload("res://scripts/atmosphere.gd"))
	doors = p.group(root,"InteractiveDoors",Vector3.ZERO)
	p.group(root,"PlayerSpawn",Vector3(0,0.1,8))
	build_door_resource()
	architecture_layout()
	reception()
	for i in range(3):
		patient_room(i)
	station()
	security()
	utility()
	p.wheelchair(furniture,Vector3(-1.2,0,-7))
	p.trolley(furniture,Vector3(1.2,0,-17),PI/2)
	p.papers(furniture,Vector3(0.8,0.04,-11),6)
	lighting_setup(root)

func build_door_resource() -> void:
	var hinge := Node3D.new()
	hinge.name = "HospitalDoor"
	hinge.set_script(preload("res://scripts/door.gd"))
	var leaf := AnimatableBody3D.new()
	leaf.name = "Leaf"
	leaf.sync_to_physics = false
	hinge.add_child(leaf)
	var collision := CollisionShape3D.new()
	collision.name = "Collision"
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.5,2.35,0.09)
	collision.shape = shape
	collision.position = Vector3(0.75,1.175,0)
	leaf.add_child(collision)
	p.box(leaf,"DoorSlab",Vector3(0.75,1.175,0),Vector3(1.5,2.35,0.09),"wood",false)
	for side in [-1,1]:
		p.box(leaf,"KickPlate",Vector3(0.75,0.2,side*0.051),Vector3(1.4,0.3,0.012),"metal",false)
		p.box(leaf,"GlassPane",Vector3(0.75,1.7,side*0.052),Vector3(0.48,0.58,0.014),"glass",false)
		p.box(leaf,"Handle",Vector3(1.3,1.05,side*0.1),Vector3(0.19,0.04,0.08),"metal",false)
	set_owners(hinge,hinge)
	door_scene = PackedScene.new()
	door_scene.pack(hinge)
	ResourceSaver.save(door_scene,"res://scenes/door.tscn",ResourceSaver.FLAG_CHANGE_PATH)
	door_scene.take_over_path("res://scenes/door.tscn")
	hinge.free()

func set_owners(node: Node, root: Node) -> void:
	for child in node.get_children():
		child.owner = root
		if child.scene_file_path.is_empty():
			set_owners(child,root)

func door(label: String, pos: Vector3, angle: float, swing: float, locked: bool = false) -> void:
	var instance = door_scene.instantiate()
	instance.name = label.replace(" ","")
	instance.display_name = label
	instance.locked = locked
	instance.open_angle = swing
	instance.lock_reason = "Emergency power and authorization required." if label == "Emergency exit" else "Main entrance sealed from outside."
	instance.position = pos
	instance.rotation.y = angle
	doors.add_child(instance)

func architecture_layout() -> void:
	p.box(architecture,"ReceptionFloor",Vector3(0,-0.15,8),Vector3(18,0.3,8),"tile")
	p.box(architecture,"WardFloor",Vector3(0,-0.15,-11),Vector3(18,0.3,30),"tile")
	for x in [-9,9]:
		p.box(architecture,"Perimeter",Vector3(x,1.65,-7),Vector3(0.24,3.3,38),"wall")
	p.box(architecture,"NorthWall",Vector3(0,1.65,-26),Vector3(18,3.3,0.24),"wall")
	p.box(architecture,"EntranceLeft",Vector3(-5,1.65,12),Vector3(8,3.3,0.24),"wall")
	p.box(architecture,"EntranceRight",Vector3(4.75,1.65,12),Vector3(8.5,3.3,0.24),"wall")
	# South entrance opening is x=-1..0.5. Locked leaf fully seals it.
	p.box(architecture,"EntranceLintel",Vector3(-0.25,2.83,12),Vector3(1.5,0.94,0.24),"wall")
	door("Main entrance",Vector3(-1,0,12),0,90,true)
	for z in [4,-4,-14,-24]:
		for x in [-5.5,5.5]:
			p.box(architecture,"RoomPartition",Vector3(x,1.65,z),Vector3(7,3.3,0.2),"wall")
	# Corridor side walls, each with a full-height 1.5 m doorway.
	var centers := [0.0,-9.0,-19.0]
	for side in [-1,1]:
		for i in range(3):
			var center: float = centers[i]
			var low: float = [ -4.0,-14.0,-24.0 ][i]
			var high: float = [ 4.0,-4.0,-14.0 ][i]
			var x: float = side*2.0
			p.box(architecture,"CorridorWall",Vector3(x,1.65,(low+center-0.75)/2),Vector3(0.2,3.3,center-0.75-low),"wall")
			p.box(architecture,"CorridorWall",Vector3(x,1.65,(high+center+0.75)/2),Vector3(0.2,3.3,high-center-0.75),"wall")
			p.box(architecture,"Lintel",Vector3(x,2.83,center),Vector3(0.2,0.94,1.5),"wall")
			for z in [center-0.8,center+0.8]:
				p.box(architecture,"DoorFrame",Vector3(x,1.2,z),Vector3(0.3,2.4,0.09),"metal",false)
			var label: String = ["Security office","Patient 101","Patient 102"][i] if side == -1 else ["Nurse station","Utility storage","Patient 103"][i]
			door(label,Vector3(x,0,center+0.75),PI/2,90 if side == -1 else -90)
			p.text(architecture,label.to_upper(),Vector3(x-side*0.13,2.65,center),-side*PI/2,28)
			# Washable wall protection rails stop at door openings.
			for end in [Vector2(low,center-0.9),Vector2(center+0.9,high)]:
				p.box(architecture,"ProtectionRail",Vector3(x-side*0.14,0.92,(end.x+end.y)/2),Vector3(0.07,0.13,end.y-end.x),"fabric",false)
				p.box(architecture,"LowerWallPaint",Vector3(x-side*0.107,0.43,(end.x+end.y)/2),Vector3(0.014,0.86,end.y-end.x),"fabric",false)
				p.box(architecture,"Skirting",Vector3(x-side*0.13,0.055,(end.x+end.y)/2),Vector3(0.04,0.11,end.y-end.x),"black",false)
	# Last 2 m of corridor provides the exit alcove; sealed side closets.
	for x in [-5.5,5.5]:
		p.box(architecture,"RearClosetWall",Vector3(x,1.65,-25),Vector3(7,3.3,2),"wall")
	# Exit door sits against the sealed north wall; no traversable outside area yet.
	door("Emergency exit",Vector3(-0.75,0,-25.83),0,90,true)
	p.text(architecture,"EXIT\nEMERGENCY ONLY",Vector3(0,2.78,-25.7),0,28)
	p.text(architecture,"RESTRICTED / AUTHORIZED STAFF",Vector3(0,1.4,-25.72),0,16)
	# Segmented suspended panels, with missing panels exposing the dark slab.
	p.box(architecture,"CeilingSlab",Vector3(0,3.55,-7),Vector3(18,0.2,38),"black")
	for x in range(-8,9,2):
		for z in range(-25,12,2):
			if posmod(x*7+z*3,19) == 0:
				continue
			var panel := p.box(architecture,"CeilingPanel",Vector3(x,3.3,z),Vector3(1.96,0.05,1.96),"wall",false)
			if x == -4 and z == -9:
				panel.rotation.z = 0.16
	for i in range(30):
		# Thin wall scars and floor residue; no collision or transparent overdraw.
		var side := -1 if i%2 == 0 else 1
		var z := -24.0 + i*0.9
		p.box(architecture,"DampScarring",Vector3(side*1.885,1.3+posmod(i,4)*0.12,z),Vector3(0.006,0.13+posmod(i,3)*0.1,0.22),"stain",false)
	for i in range(14):
		var stain := p.box(architecture,"FloorResidue",Vector3(sin(i*7.0)*1.4,0.006,-24+i*2.4),Vector3(0.25+posmod(i,3)*0.13,0.005,0.6),"stain",false)
		stain.rotation.y = i*0.6

func reception() -> void:
	var g := p.group(furniture,"ReceptionAndWaiting",Vector3.ZERO)
	p.box(g,"ReceptionCounter",Vector3(-4.4,0.55,6.8),Vector3(5.3,1.1,1.2),"wood")
	p.box(g,"Countertop",Vector3(-4.4,1.15,6.8),Vector3(5.5,0.12,1.4),"metal")
	p.box(g,"ReturnCounter",Vector3(-6.5,0.55,8),Vector3(1.1,1.1,1.6),"wood")
	p.monitor(g,Vector3(-4.7,1.22,6.6),PI)
	p.papers(g,Vector3(-3,1.22,6.8))
	p.chair(g,Vector3(-4.8,0,5.5),PI)
	for z in [6,7.1,8.2,9.3]:
		p.chair(g,Vector3(7.9,0,z),-PI/2)
	p.chair(g,Vector3(5.6,0,8),-0.6)
	p.papers(g,Vector3(5.6,0.02,9),7)
	p.text(g,"MIDNIGHT HOSPITAL",Vector3(-4.5,2.6,4.15),0,54)
	p.text(g,"RECEPTION / ADMISSIONS",Vector3(-4.5,2.2,4.15),0,26)
	p.box(g,"Directory",Vector3(5.1,1.8,4.16),Vector3(3,1.8,0.05),"black",false)
	p.text(g,"FLOOR 01 / DIRECTORY\n\n101 - 103    PATIENT WARD\nSECURITY     WEST\nNURSE STATION     EAST\nEMERGENCY EXIT     NORTH",Vector3(5.1,1.8,4.2),0,24)
	# Clock face looks south, with both hands fixed at twelve.
	p.rod(g,Vector3(0,2.55,4.18),0.3,0.07,"linen",Vector3(PI/2,0,0))
	p.rod(g,Vector3(0,2.55,4.225),0.035,0.02,"black",Vector3(PI/2,0,0))
	p.box(g,"MidnightHands",Vector3(0,2.66,4.23),Vector3(0.022,0.23,0.015),"black",false)
	for i in range(12):
		var a := i*TAU/12
		p.box(g,"ClockTick",Vector3(sin(a)*0.25,2.55+cos(a)*0.25,4.23),Vector3(0.025,0.025,0.01),"black",false)
	p.text(g,"WARD  /  KEEP QUIET",Vector3(0,2.7,-3.88),0,28)

func patient_room(index: int) -> void:
	var positions := [Vector3(-5.5,0,-9),Vector3(-5.5,0,-19),Vector3(5.5,0,-19)]
	var g := p.group(furniture,"PatientRoom"+str(101+index),positions[index])
	p.bed(g,Vector3(-1.25,0,-2.4 if index == 2 else -1),0 if index != 1 else PI)
	p.cabinet(g,Vector3(0.2,0,-2.0))
	p.iv(g,Vector3(-0.1,0,-0.6))
	p.box(g,"MonitorCart",Vector3(1.6,0.5,-2.6),Vector3(0.75,1,0.55),"metal")
	p.monitor(g,Vector3(1.6,1.02,-2.6))
	p.chair(g,Vector3(1.4,0,1.8),index*0.6)
	p.papers(g,Vector3(0.2,1.02,-2.0),3)
	p.rod(g,Vector3(0.6,2.7,0),0.025,4.5,"metal",Vector3(PI/2,0,0))
	for i in range(12):
		p.box(g,"PrivacyCurtainFold",Vector3(0.6+sin(i)*0.045,1.75,-1.7+i*0.15),Vector3(0.07,1.8,0.17),"fabric",false)
	var outer_x := -3.35 if index < 2 else 3.35
	p.box(g,"WindowDarkExterior",Vector3(outer_x,1.95,-0.2),Vector3(0.06,1.5,3.5),"glass",false)
	for z in [-1.95,-0.2,1.55]:
		p.box(g,"WindowMullion",Vector3(outer_x*0.985,1.95,z),Vector3(0.08,1.6,0.05),"metal",false)
	p.box(g,"WindowSill",Vector3(outer_x*0.985,1.16,-0.2),Vector3(0.18,0.08,3.6),"linen",false)
	if index == 1:
		p.chair(g,Vector3(-1.8,0.2,1.5),1.4)
		p.papers(g,Vector3(-1.7,0.03,1),8)
	if index == 2:
		p.bed(g,Vector3(1.6,0,0.8),PI)
		p.text(g,"OBSERVATION 103\nDO NOT WAKE THE PATIENT",Vector3(0,2.3,-4.87),0,22)

func station() -> void:
	var g := p.group(furniture,"NurseStation",Vector3(5.5,0,0))
	p.box(g,"NurseCounter",Vector3(0,0.55,1.8),Vector3(4.8,1.1,0.9),"wood")
	p.box(g,"Worktop",Vector3(0,1.15,1.8),Vector3(5,0.1,1.1),"metal")
	p.monitor(g,Vector3(-0.8,1.21,1.8))
	p.papers(g,Vector3(1.3,1.21,1.8),7)
	for x in [-1.5,0,1.5]:
		p.cabinet(g,Vector3(x,0,-3.5),0,1.8)
	p.chair(g,Vector3(-0.8,0,0.6),PI)
	p.trolley(g,Vector3(2.3,0,-0.8),PI/2)
	p.text(g,"NURSING / NIGHT SHIFT\nEVACUATE WITHOUT PERSONAL EFFECTS",Vector3(0,2.5,-3.87),0,27)

func security() -> void:
	var g := p.group(furniture,"SecurityOffice",Vector3(-5.5,0,0))
	p.box(g,"SecurityDesk",Vector3(0,0.42,-2.8),Vector3(3.6,0.84,0.9),"wood")
	for x in [-1.05,0,1.05]:
		p.monitor(g,Vector3(x,0.85,-2.8))
	p.text(g,"CCTV / FEED LOST",Vector3(0,2.1,-3.87),0,28)
	p.chair(g,Vector3(0,0,-1.5))
	p.cabinet(g,Vector3(-2.6,0,2.5),PI/2,2.1)
	p.box(g,"KeyStorage",Vector3(1.9,1.55,-3.8),Vector3(1,0.8,0.12),"metal",false)
	for x in [1.6,1.9,2.2]:
		p.rod(g,Vector3(x,1.55,-3.7),0.02,0.13,"rust")
	p.box(g,"NoticeBoard",Vector3(-1.7,1.8,3.82),Vector3(2.3,1.35,0.05),"wood",false)
	p.text(g,"PROJECT MIDNIGHT\nRESTRICTED ACCESS\n\nTRANSFER 00:00\nDESTROY ALL DUPLICATE RECORDS",Vector3(-1.7,1.8,3.77),PI,22)
	p.box(g,"ElectricalRack",Vector3(2.6,0.8,2.6),Vector3(0.65,1.6,0.65),"black")
	for y in [0.4,0.7,1.0,1.3]:
		p.box(g,"RackVent",Vector3(2.6,y,2.94),Vector3(0.5,0.05,0.02),"metal",false)

func utility() -> void:
	var g := p.group(furniture,"UtilityAndStorage",Vector3(5.5,0,-9))
	for x in [2.4]:
		for y in [0.18,0.85,1.5,2.2]:
			p.box(g,"SupplyShelf",Vector3(x,y,-1),Vector3(1.1,0.06,4.8),"metal")
			for z in [-2.8,-1,0.7]:
				p.box(g,"SupplyBox",Vector3(x,y+0.25,z),Vector3(0.7,0.44,0.65),"wood")
		for z in [-3.35,1.35]:
			p.box(g,"ShelfPost",Vector3(x,1.2,z),Vector3(0.06,2.4,0.06),"rust",false)
	p.box(g,"FusePanel",Vector3(0,1.5,-4.85),Vector3(1.4,1.6,0.18),"metal",false)
	for i in range(5):
		p.box(g,"FuseSwitch",Vector3(-0.45+i*0.22,1.5,-4.72),Vector3(0.08,0.23,0.06),"black",false)
	p.text(g,"EMERGENCY POWER\nISOLATED - ENGINEER REQUIRED",Vector3(0,2.55,-4.82),0,23)
	p.rod(g,Vector3(0.8,0.3,2),0.23,0.55,"fabric")
	p.rod(g,Vector3(1,1.1,2.1),0.02,2.0,"wood")
	p.box(g,"MopHead",Vector3(1,0.1,2.1),Vector3(0.45,0.12,0.2),"linen",false)
	p.trolley(g,Vector3(-0.3,0,2.5))

func light_at(pos: Vector3, energy: float, color: Color, radius: float = 6.0, label: String = "Fluorescent") -> void:
	var light := OmniLight3D.new()
	light.name = label
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = radius
	light.omni_attenuation = 1.4
	light.shadow_enabled = false
	lighting.add_child(light)
	p.box(lighting,"FluorescentHousing",pos+Vector3(0,0.18,0),Vector3(1.5,0.09,0.32),"metal",false)
	p.box(lighting,"FluorescentTube",pos+Vector3(0,0.12,0),Vector3(1.35,0.025,0.16),"glow",false)

func lighting_setup(root: Node3D) -> void:
	for z in [8.0,1.0,-7.0,-15.0,-22.0]:
		light_at(Vector3(0,3.05,z),1.0,Color("9cc6bc"),6.5,"FaultyFluorescent" if z == -7 else "Fluorescent")
	for x in [-5.5,5.5]:
		for z in [0.0,-9.0,-19.0]:
			light_at(Vector3(x,3.05,z),0.8,Color("8caaa7"),5.4)
	light_at(Vector3(0,2.65,-25),1.2,Color("ed4f44"),4,"ExitEmergencyLight")
	p.box(lighting,"ExitSign",Vector3(0,2.8,-25.65),Vector3(1.5,0.45,0.08),"glow",false)
	p.text(lighting,"EXIT",Vector3(0,2.8,-25.58),0,44)
	var world := WorldEnvironment.new()
	world.name = "HospitalAtmosphere"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("101a1e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("789296")
	env.ambient_light_energy = 0.32
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.008
	env.fog_light_color = Color("1b3034")
	world.environment = env
	root.add_child(world)
	var particles := CPUParticles3D.new()
	particles.name = "ReceptionDust"
	particles.position = Vector3(0,1.6,6)
	particles.amount = 32
	particles.lifetime = 14
	particles.preprocess = 3
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = Vector3(5,1.2,5)
	particles.gravity = Vector3(0,-0.008,0)
	particles.initial_velocity_min = 0.01
	particles.initial_velocity_max = 0.03
	particles.scale_amount_min = 0.012
	particles.scale_amount_max = 0.025
	var mote := SphereMesh.new()
	mote.radius = 0.5
	mote.height = 1
	mote.radial_segments = 4
	mote.rings = 2
	particles.mesh = mote
	root.add_child(particles)
