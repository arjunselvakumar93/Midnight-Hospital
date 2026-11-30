extends RefCounted
## Original, reusable modular construction for the underground morgue chapter.
var p=preload("res://scripts/props.gd").new()
var doors:Node3D
var surfaces:Dictionary={}
func build(root:Node3D) -> void:
	root.set_script(preload("res://scripts/campaign/morgue_main.gd"));root.set_meta("chapter_id",3);root.set_meta("chapter_title","THE FORGOTTEN")
	for data in [["wall",Color("344247"),.94,0.0],["tile",Color("26343a"),.72,.08],["metal",Color("68797d"),.56,.45],["rust",Color("764d3e"),.86,.12],["linen",Color("a4b0a9"),.96,0.0],["glass",Color("263e43"),.22,.2],["glow",Color("7eafa9"),.42,.15]]:
		var material=p.palette.get_material(data[0]).duplicate();material.albedo_color=data[1];material.roughness=data[2];material.metallic=data[3];surfaces[data[0]]=material
	var hospital=Node3D.new();hospital.name="HospitalFloor";root.add_child(hospital)
	var architecture=p.group(hospital,"Architecture",Vector3.ZERO)
	var furniture=p.group(hospital,"Furniture",Vector3.ZERO)
	doors=p.group(hospital,"InteractiveDoors",Vector3.ZERO)
	var lights=p.group(hospital,"Lighting",Vector3.ZERO);lights.set_script(preload("res://scripts/atmosphere.gd"))
	p.group(hospital,"PlayerSpawn",Vector3(0,.1,8))
	box(architecture,"BasaltFloor",Vector3(0,-.16,-15),Vector3(18,.32,48),"tile")
	box(architecture,"LowCeiling",Vector3(0,3.2,-15),Vector3(18,.24,48),"wall")
	for x in [-9,9]:box(architecture,"OuterWall",Vector3(x,1.52,-15),Vector3(.2,3.04,48),"wall")
	box(architecture,"SouthWall",Vector3(0,1.52,9),Vector3(18,3.04,.2),"wall")
	for x in [-5,5]:box(architecture,"NorthWing",Vector3(x,1.52,-39),Vector3(8.5,3.04,.2),"wall")
	box(architecture,"ExitLintel",Vector3(0,2.75,-39),Vector3(1.6,.58,.2),"wall")
	box(architecture,"TunnelFloor",Vector3(0,-.16,-40.5),Vector3(4,.32,3),"tile")
	box(architecture,"TunnelEnd",Vector3(0,1.52,-42),Vector3(4,3.04,.2),"wall")
	box(architecture,"TunnelRoof",Vector3(0,3.2,-40.5),Vector3(4,.24,3),"wall")
	for x in [-2,2]:box(architecture,"TunnelSide",Vector3(x,1.52,-40.5),Vector3(.2,3.04,3),"wall")
	door("Mainentrance","SEALED SURFACE ACCESS",Vector3(-.75,0,8.8),0,90)
	door("Emergencyexit","RESTRICTED SERVICE TUNNEL",Vector3(-.75,0,-39),0,-90)
	var names=["Morgue reception","Cold storage","Examination room","Refrigerated chambers","Maintenance workshop","Service corridor","Generator room","Restricted tunnel"]
	var mapping:Dictionary={}
	for row in range(4):
		var z=1.0-row*9.0
		for side in [-1,1]:
			var index=row*2+(0 if side==-1 else 1);var center=Vector3(side*5.5,0,z)
			box(architecture,"RoomEnd",center+Vector3(0,1.52,4.5),Vector3(7,3.04,.2),"wall")
			box(architecture,"RoomEnd",center+Vector3(0,1.52,-4.5),Vector3(7,3.04,.2),"wall")
			for dz in [-2.6,2.6]:box(architecture,"ServicePartition",Vector3(side*2,1.52,z+dz),Vector3(.2,3.04,3.8),"wall")
			box(architecture,"DoorLintel",Vector3(side*2,2.68,z),Vector3(.2,.72,1.5),"wall")
			door("Room"+str(index),names[index],Vector3(side*2,0,z+.75),PI/2,90 if side==-1 else -90)
			p.text(architecture,names[index].to_upper(),Vector3(side*1.86,2.31,z),-side*PI/2,20)
			var room=p.group(furniture,"Room"+str(index),center);mapping[str(room.name)]="Room"+str(index)
			room_contents(room,index,side)
			light(lights,center+Vector3(0,2.72,0),.42,Color("83a6ad"),4.3)
	for z in [7,0,-8,-17,-26,-34,-39]:light(lights,Vector3(0,2.72,z),.55,Color("789398"),5)
	var fault=light(lights,Vector3(0,2.7,-19),.65,Color("9dc1c2"),5);fault.name="FaultyFluorescent"
	var exit=box(lights,"ExitSign",Vector3(0,2.52,-38.7),Vector3(1.3,.28,.04),"glow",false);exit.name="ExitSign";exit.hide();p.text(exit,"SERVICE TUNNEL",Vector3(0,0,.03),0,14)
	var env_node=WorldEnvironment.new();env_node.name="HospitalAtmosphere";hospital.add_child(env_node)
	var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("071014");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("53656a");env.ambient_light_energy=.2;env.fog_enabled=true;env.fog_light_color=Color("111e22");env.fog_density=.012;env_node.environment=env
	var dust=CPUParticles3D.new();dust.name="ReceptionDust";dust.amount=30;dust.lifetime=9;dust.position=Vector3(0,2.5,-18);dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX;dust.emission_box_extents=Vector3(7,.7,20);dust.gravity=Vector3(0,-.012,0);dust.scale_amount_min=.007;dust.scale_amount_max=.018
	var mote=SphereMesh.new();mote.radius=.5;mote.height=1;mote.radial_segments=4;mote.rings=2;dust.mesh=mote;hospital.add_child(dust)
	hospital.set_meta("room_doors",mapping)
	hospital.set_meta("ambience_beds",[[Vector3(0,2,7),"drip"],[Vector3(-5.5,2,1),"machinery"],[Vector3(5.5,2,1),"vent"],[Vector3(-5.5,2,-17),"drip"],[Vector3(5.5,2,-17),"machinery"],[Vector3(-5.5,2,-26),"vent"],[Vector3(0,2,-34),"buzz"]])
	hospital.set_meta("hiding_locker_poses",[[Vector3(-8,0,2),PI/2],[Vector3(8,0,-7),-PI/2],[Vector3(-8,0,-16),PI/2],[Vector3(8,0,-25),-PI/2],[Vector3(-8,0,-32),PI/2]])
	hospital.set_meta("hiding_bed_poses",[])
func room_contents(room:Node3D,index:int,side:int) -> void:
	if index==0:
		p.box(room,"IntakeDesk",Vector3(0,.6,1.2),Vector3(2.3,1.2,.75),"metal")
		p.papers(room,Vector3(0,1.22,1.15),4);p.monitor(room,Vector3(.7,1.23,1.1))
		p.text(room,"MORGUE / NIGHT INTAKE",Vector3(0,2.25,-2.7),PI,19)
	elif index==1:
		for row in range(2):
			for level in range(3):
				var x=-1.5+row*3.0;var y=.5+level*.75
				box(room,"RefrigeratedDrawer",Vector3(x,y,-1.5),Vector3(1.65,.62,1.7),"metal")
				box(room,"DrawerHandle",Vector3(x,y,-.62),Vector3(.45,.035,.035),"rust",false)
				box(room,"DrawerLabel",Vector3(x,y+.15,-.58),Vector3(.36,.08,.012),"linen",false)
		p.text(room,"COLD STORAGE / 4°C",Vector3(0,2.7,-3.8),PI,16)
	elif index==2:
		p.bed(room,Vector3(0,0,-.7));p.trolley(room,Vector3(-1.7,0,-2.1));p.monitor(room,Vector3(1.6,.8,-2.3))
		box(room,"Drain",Vector3(0,.012,-2.5),Vector3(1.2,.015,.7),"rust",false)
	elif index==3:
		for x in [-1.7,0,1.7]:
			box(room,"ChamberShell",Vector3(x,1.25,-1.7),Vector3(1.3,2.5,1.3),"metal")
			box(room,"GlassPanel",Vector3(x,1.3,-1.02),Vector3(.85,1.5,.025),"glass",false)
			box(room,"BodyTray",Vector3(x,1.25,-1.0),Vector3(.7,.08,.1),"linen",false)
			p.text(room,"013" if x==0 else "EMPTY",Vector3(x,1.85,-.99),0,12)
	elif index==4:
		box(room,"WorkshopBench",Vector3(0,.55,-2),Vector3(3,.95,.8),"metal")
		for x in [-1,0,1]:p.rod(room,Vector3(x,1.08,-1.8),.045,.28,"rust",Vector3(PI/2,0,0))
		for x in [-1.8,-.9,0,.9,1.8]:box(room,"ToolHook",Vector3(x,1.75,-3.1),Vector3(.3,.05,.04),"metal",false)
		box(room,"PartsCrate",Vector3(1.5,.4,-.8),Vector3(.7,.7,.7),"wood")
	elif index==5:
		for x in [-1.8,-1.1,-.4,.3,1,1.7]:p.rod(room,Vector3(x,1.3,-2),.065,3,"metal")
		for y in [.6,1.2,1.8]:p.rod(room,Vector3(0,y,-2),.045,3.8,"rust",Vector3(0,0,PI/2))
		p.text(room,"VIBRATION SENSOR / LINE B",Vector3(0,2,-3.9),PI,13)
	elif index==6:
		box(room,"GeneratorBlock",Vector3(0,1,-1.5),Vector3(2.8,1.9,2),"metal")
		for x in [-.7,0,.7]:box(room,"GeneratorVent",Vector3(x,1,-.46),Vector3(.34,.85,.04),"black",false)
		for x in [-1.5,1.5]:p.rod(room,Vector3(x,1.5,-2),.12,1.3,"rust",Vector3(PI/2,0,0))
		p.monitor(room,Vector3(0,.7,.7))
	elif index==7:
		for x in [-1.3,0,1.3]:box(room,"TunnelBrace",Vector3(x,1.5,-2.2),Vector3(.12,3,.16),"rust",false)
		box(room,"RestrictedBulkhead",Vector3(0,1.4,-3),Vector3(2.7,2.8,.3),"metal")
		p.text(room,"DO NOT OPEN / LOWER TUNNEL",Vector3(0,2.5,-2.8),PI,14)
	p.cabinet(room,Vector3(side*2.35,0,-2.9),-side*PI/2,1.8)
func box(parent:Node3D,label:String,at:Vector3,size:Vector3,kind:String,solid:bool=true) -> Node3D:
	var node=p.box(parent,label,at,size,kind,solid)
	var visual=node.get_node_or_null("MeshInstance3D") as MeshInstance3D
	if visual and surfaces.has(kind):visual.material_override=surfaces[kind]
	return node
func light(parent:Node3D,at:Vector3,energy:float,color:Color,radius:float) -> OmniLight3D:
	var lamp=OmniLight3D.new();lamp.position=at;lamp.light_energy=energy;lamp.light_color=color;lamp.omni_range=radius;lamp.shadow_enabled=false;parent.add_child(lamp)
	box(parent,"Fixture",at+Vector3(0,.16,0),Vector3(.9,.05,.24),"metal",false)
	return lamp
func door(id:String,title:String,at:Vector3,angle:float,swing:float) -> void:
	var instance=load("res://scenes/door.tscn").instantiate();instance.name=id;instance.display_name=title;instance.position=at;instance.rotation.y=angle;instance.open_angle=swing;doors.add_child(instance)
