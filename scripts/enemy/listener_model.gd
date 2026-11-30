extends Node3D
## Original low-profile, ear-forward procedural silhouette.
var clock:=0.0
var stride:=0.0
var legs:Array[Node3D]=[]
var arms:Array[Node3D]=[]
var torso:Node3D
var head:Node3D
var p=preload("res://scripts/props.gd").new()
var cloth:Material
var rubber:Material
var cold_metal:Material
func _ready() -> void:
	cloth=p.palette.get_material("linen").duplicate()
	cloth.albedo_color=Color("394b50");cloth.roughness=0.96
	rubber=p.palette.get_material("black").duplicate();rubber.albedo_color=Color("121a1c")
	cold_metal=p.palette.get_material("metal").duplicate();cold_metal.albedo_color=Color("81969a");cold_metal.metallic=0.35
	torso=Node3D.new();torso.name="StoopedCoat";torso.position=Vector3(0,1.15,0);torso.rotation.x=.24;add_child(torso)
	part(torso,"Torso",Vector3(0,.2,0),Vector3(.42,.78,.3),cloth)
	part(torso,"ShoulderWrap",Vector3(0,.5,.02),Vector3(.58,.18,.34),cloth)
	head=Node3D.new();head.name="ListeningHead";head.position=Vector3(0,.9,-.06);torso.add_child(head)
	part(head,"Mask",Vector3(0,0,-.06),Vector3(.27,.34,.22),rubber)
	part(head,"EyeBand",Vector3(0,.075,-.185),Vector3(.3,.095,.035),cold_metal)
	for side in [-1,1]:
		var ear=part(head,"EarDish",Vector3(side*.29,.06,.03),Vector3(.2,.28,.08),cold_metal)
		ear.rotation.z=side*.22
		part(head,"EarInset",Vector3(side*.29,.06,-.018),Vector3(.115,.18,.018),rubber)
	for i in range(5):part(head,"MaskSeam",Vector3(-.09+i*.045,-.16,-.18),Vector3(.008,.07,.008),cold_metal)
	for side in [-1,1]:
		var arm=Node3D.new();arm.name="LongSleeve";arm.position=Vector3(side*.29,.45,0);torso.add_child(arm)
		rod(arm,Vector3(0,-.43,0),.075,.88,cloth)
		part(arm,"HangingHand",Vector3(0,-.92,-.04),Vector3(.1,.2,.11),rubber)
		for finger in range(3):rod(arm,Vector3(-.055+finger*.055,-1.06,-.05),.014,.18,rubber)
		arms.append(arm)
		var leg=Node3D.new();leg.name="UnsteadyLeg";leg.position=Vector3(side*.14,.82,.04);torso.add_child(leg)
		rod(leg,Vector3(0,-.37,0),.082,.72,cloth)
		part(leg,"Foot",Vector3(0,-.78,-.08),Vector3(.15,.12,.27),rubber)
		legs.append(leg)
	part(torso,"TrailingIdentification",Vector3(0,-.34,.16),Vector3(.16,.2,.015),cold_metal)
	p.text(torso,"LISTENER",Vector3(0,-.34,.175),PI,9)
func part(parent: Node3D,label: String,at: Vector3,size: Vector3,material: Material) -> Node3D:
	var mesh=SphereMesh.new();mesh.radius=.5;mesh.height=1;mesh.radial_segments=12;mesh.rings=6
	var node=MeshInstance3D.new();node.name=label;node.mesh=mesh;node.position=at;node.scale=size;node.material_override=material;parent.add_child(node);return node
func rod(parent: Node3D,at: Vector3,radius: float,height: float,material: Material) -> void:
	var mesh=CylinderMesh.new();mesh.top_radius=radius*.82;mesh.bottom_radius=radius;mesh.height=height;mesh.radial_segments=10
	var node=MeshInstance3D.new();node.mesh=mesh;node.position=at;node.material_override=material;parent.add_child(node)
func animate(delta: float,state: String,speed: float,state_time: float) -> void:
	clock+=delta;stride=clampf(speed/3,0,1)
	torso.position.y=1.15+sin(clock*1.35)*.025
	torso.rotation.z=sin(clock*.42)*.035+(sin(state_time*7)*.08 if state in ["Suspicious","Search"] else 0)
	head.rotation.y=sin(clock*.7)*.28 if state in ["Idle","Suspicious","Investigate","Search"] else 0
	head.rotation.x=sin(clock*1.7)*.045
	for i in range(2):
		var wave=sin(clock*(1.9 if stride<.2 else 5.4)+i*PI)
		legs[i].rotation.x=wave*.22*stride
		arms[i].rotation.x=-.45+wave*.34*stride
