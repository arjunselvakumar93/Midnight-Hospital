extends RefCounted
## Modular neural-observation laboratory; all geometry uses original procedural props.
var p=preload("res://scripts/props.gd").new()
var doors:Node3D
func build(root:Node3D) -> void:
	root.set_script(preload("res://scripts/campaign/lab_main.gd"));root.set_meta("chapter_id",4);root.set_meta("chapter_title","PROJECT MIDNIGHT")
	var hospital=Node3D.new();hospital.name="HospitalFloor";root.add_child(hospital)
	var architecture=p.group(hospital,"Architecture",Vector3.ZERO);var furniture=p.group(hospital,"Furniture",Vector3.ZERO)
	doors=p.group(hospital,"InteractiveDoors",Vector3.ZERO)
	var lights=p.group(hospital,"Lighting",Vector3.ZERO);lights.set_script(preload("res://scripts/atmosphere.gd"))
	p.group(hospital,"PlayerSpawn",Vector3(0,.1,8))
	p.box(architecture,"Floor",Vector3(0,-.16,-15),Vector3(18,.32,48),"tile")
	p.box(architecture,"Ceiling",Vector3(0,3.2,-15),Vector3(18,.24,48),"wall")
	for x in [-9,9]:p.box(architecture,"OuterWall",Vector3(x,1.52,-15),Vector3(.2,3.04,48),"wall")
	p.box(architecture,"SouthWall",Vector3(0,1.52,9),Vector3(18,3.04,.2),"wall")
	for x in [-5,5]:p.box(architecture,"NorthWing",Vector3(x,1.52,-39),Vector3(8.5,3.04,.2),"wall")
	p.box(architecture,"ExitLintel",Vector3(0,2.75,-39),Vector3(1.6,.58,.2),"wall")
	for x in [-2,2]:p.box(architecture,"LiftSide",Vector3(x,1.52,-40.5),Vector3(.2,3.04,3),"wall")
	p.box(architecture,"LiftFloor",Vector3(0,-.16,-40.5),Vector3(4,.32,3),"tile")
	p.box(architecture,"LiftEnd",Vector3(0,1.52,-42),Vector3(4,3.04,.2),"wall")
	p.box(architecture,"LiftRoof",Vector3(0,3.2,-40.5),Vector3(4,.24,3),"wall")
	door("Mainentrance","SEALED NEURAL WING",Vector3(-.75,0,8.8),0,90)
	door("Emergencyexit","CONTAINMENT LIFT",Vector3(-.75,0,-39),0,-90)
	var names=["Observation control","Consent archive","Signal lab","Neural cradle","Isolation theater","Analysis suite","Restricted records","Containment lift"]
	var mapping={}
	for row in range(4):
		var z=1.0-row*9.0
		for side in [-1,1]:
			var index=row*2+(0 if side==-1 else 1);var center=Vector3(side*5.5,0,z)
			for dz in [-4.5,4.5]:p.box(architecture,"RoomEnd",center+Vector3(0,1.52,dz),Vector3(7,3.04,.2),"wall")
			for dz in [-2.6,2.6]:p.box(architecture,"Partition",Vector3(side*2,1.52,z+dz),Vector3(.2,3.04,3.8),"wall")
			p.box(architecture,"DoorLintel",Vector3(side*2,2.68,z),Vector3(.2,.72,1.5),"wall")
			door("Room"+str(index),names[index],Vector3(side*2,0,z+.75),PI/2,90 if side==-1 else -90)
			p.text(architecture,names[index].to_upper(),Vector3(side*1.86,2.31,z),-side*PI/2,18)
			var room=p.group(furniture,"Room"+str(index),center);mapping[str(room.name)]="Room"+str(index)
			room_content(room,index)
			var lamp=OmniLight3D.new();lamp.position=center+Vector3(0,2.65,0);lamp.light_color=Color("8eb9c3");lamp.light_energy=.5;lamp.omni_range=4.4;lamp.shadow_enabled=false;lights.add_child(lamp)
	for z in [7,0,-8,-17,-26,-34,-39]:
		var lamp=OmniLight3D.new();lamp.position=Vector3(0,2.7,z);lamp.light_color=Color("8ab4c0");lamp.light_energy=.62;lamp.omni_range=5;lamp.shadow_enabled=false;lights.add_child(lamp)
	var sign=p.box(lights,"ExitSign",Vector3(0,2.52,-38.7),Vector3(1.3,.28,.04),"glow",false);sign.name="ExitSign";sign.hide();p.text(sign,"LIFT / SURFACE",Vector3(0,0,.03),0,14)
	var env_node=WorldEnvironment.new();env_node.name="HospitalAtmosphere";hospital.add_child(env_node)
	var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("071118");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("607b83");env.ambient_light_energy=.22;env.fog_enabled=true;env.fog_density=.01;env.fog_light_color=Color("14232a");env_node.environment=env
	var dust=CPUParticles3D.new();dust.name="ReceptionDust";dust.amount=28;dust.lifetime=9;dust.position=Vector3(0,2.4,-16);dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX;dust.emission_box_extents=Vector3(7,.7,20);dust.gravity=Vector3(0,-.01,0);dust.scale_amount_min=.007;dust.scale_amount_max=.016
	var mote=SphereMesh.new();mote.radius=.5;mote.height=1;mote.radial_segments=4;mote.rings=2;dust.mesh=mote;hospital.add_child(dust)
	hospital.set_meta("room_doors",mapping)
	hospital.set_meta("ambience_beds",[[Vector3(0,2,7),"vent"],[Vector3(-5.5,2,-8),"monitor"],[Vector3(5.5,2,-17),"machinery"],[Vector3(-5.5,2,-26),"buzz"],[Vector3(0,2,-34),"vent"]])
	hospital.set_meta("hiding_locker_poses",[[Vector3(-8,0,2),PI/2],[Vector3(8,0,-7),-PI/2],[Vector3(-8,0,-16),PI/2],[Vector3(8,0,-25),-PI/2],[Vector3(-8,0,-32),PI/2]])
	hospital.set_meta("hiding_bed_poses",[])
func room_content(room:Node3D,index:int) -> void:
	if index in [0,1,5,6]:
		p.box(room,"Console",Vector3(0,.65,1),Vector3(2.2,1.3,.8),"metal");p.monitor(room,Vector3(0,1.3,.45));p.papers(room,Vector3(0,1.32,1),3)
	if index==0:p.text(room,"OBSERVATION / LIVE FEED",Vector3(0,2.35,-3.2),PI,17)
	elif index==2:
		for x in [-1.2,0,1.2]:
			p.box(room,"SignalRack",Vector3(x,1.1,-1.8),Vector3(.7,2.2,.6),"metal")
			for y in [.5,1,1.5]:p.box(room,"SignalLamp",Vector3(x,y,-1.48),Vector3(.23,.12,.04),"glow",false)
	elif index==3:
		p.bed(room,Vector3(0,0,-1));p.iv(room,Vector3(1.5,0,-2));p.monitor(room,Vector3(-1.4,.8,-2))
		p.box(room,"NeuralCrown",Vector3(0,1.7,-1),Vector3(1.3,.15,.8),"metal",false)
		for x in [-.45,0,.45]:p.rod(room,Vector3(x,1.7,-1),.025,.65,"glow")
	elif index==4:
		for x in [-1.4,0,1.4]:p.box(room,"ContainmentPod",Vector3(x,1.3,-1.8),Vector3(1,2.6,1.2),"metal")
		p.text(room,"013 / SAME PATIENT",Vector3(0,2.15,-1.15),0,16)
	elif index==7:
		for x in [-1.3,0,1.3]:p.box(room,"LiftIndicator",Vector3(x,2.3,-2.8),Vector3(.5,.25,.04),"glow",false)
	p.cabinet(room,Vector3(2,0,-2.8),0,1.8)
func door(id:String,title:String,at:Vector3,angle:float,swing:float) -> void:
	var instance=load("res://scenes/door.tscn").instantiate();instance.name=id;instance.display_name=title;instance.position=at;instance.rotation.y=angle;instance.open_angle=swing;doors.add_child(instance)
