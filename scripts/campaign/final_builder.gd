extends RefCounted
## Dawn service wing leading from containment to the surface.
var p=preload("res://scripts/props.gd").new()
var doors:Node3D
func build(root:Node3D) -> void:
	root.set_script(preload("res://scripts/campaign/final_main.gd"));root.set_meta("chapter_id",5);root.set_meta("chapter_title","BEFORE SUNRISE")
	var hospital=Node3D.new();hospital.name="HospitalFloor";root.add_child(hospital)
	var architecture=p.group(hospital,"Architecture",Vector3.ZERO);var furniture=p.group(hospital,"Furniture",Vector3.ZERO);doors=p.group(hospital,"InteractiveDoors",Vector3.ZERO)
	var lights=p.group(hospital,"Lighting",Vector3.ZERO);lights.set_script(preload("res://scripts/atmosphere.gd"));p.group(hospital,"PlayerSpawn",Vector3(0,.1,8))
	p.box(architecture,"ServiceFloor",Vector3(0,-.16,-18),Vector3(18,.32,58),"tile");p.box(architecture,"Ceiling",Vector3(0,3.2,-18),Vector3(18,.24,58),"wall")
	for x in [-9,9]:p.box(architecture,"OuterWall",Vector3(x,1.52,-18),Vector3(.2,3.04,58),"wall")
	p.box(architecture,"SouthWall",Vector3(0,1.52,9),Vector3(18,3.04,.2),"wall")
	for x in [-5,5]:p.box(architecture,"NorthWing",Vector3(x,1.52,-39),Vector3(8.5,3.04,.2),"wall")
	p.box(architecture,"ExitLintel",Vector3(0,2.75,-39),Vector3(1.6,.58,.2),"wall")
	for z in [3,-7,-17,-27]:
		for x in [-6,6]:p.box(architecture,"CrossWall",Vector3(x,1.52,z),Vector3(6,3.04,.2),"wall")
	for x in [-5,5]:p.box(architecture,"SurfaceWing",Vector3(x,1.52,-48),Vector3(8.5,3.04,.2),"wall")
	p.box(architecture,"SurfaceLintel",Vector3(0,2.75,-48),Vector3(1.6,.58,.2),"wall")
	for z in [3,-7,-17,-27]:
		for side in [-1,1]:
			var at=Vector3(side*2,0,z+.75);door("Room"+str(int(absf(z)))+str(side),"SERVICE " + ("A" if side<0 else "B"),at,PI/2,90 if side<0 else -90)
	door("Mainentrance","SEALED LOWER WING",Vector3(-.75,0,8.8),0,90);door("Emergencyexit","SURFACE ACCESS",Vector3(-.75,0,-39),0,-90)
	for i in range(4):
		var z=4-i*10;var room=p.group(furniture,"Room"+str(i),Vector3(0,0,z));p.text(room,["CONTAINMENT","STAFF RECORDS","EVACUATION CONTROL","SURFACE LIFT"][i],Vector3(0,2,-3),PI,18)
		p.box(room,"Equipment",Vector3(-5,.7,-1),Vector3(1.8,1.4,.8),"metal");p.monitor(room,Vector3(-5,1.45,-1.4));p.cabinet(room,Vector3(5,0,-2),0,1.8)
		var lamp=OmniLight3D.new();lamp.position=Vector3(0,2.7,z);lamp.light_color=Color("a1bcb2") if i<3 else Color("d3a879");lamp.light_energy=.58;lamp.omni_range=5;lamp.shadow_enabled=false;lights.add_child(lamp)
	for z in [7,-3,-13,-23,-33,-39]:
		var lamp=OmniLight3D.new();lamp.position=Vector3(0,2.7,z);lamp.light_color=Color("91aca7") if z>-30 else Color("d0a06d");lamp.light_energy=.68;lamp.omni_range=5.5;lamp.shadow_enabled=false;lights.add_child(lamp)
	var exit=p.box(lights,"ExitSign",Vector3(0,2.52,-38.7),Vector3(1.3,.28,.04),"glow",false);exit.name="ExitSign";exit.hide();p.text(exit,"DAWN / EXIT",Vector3(0,0,.03),0,14)
	var environment=WorldEnvironment.new();environment.name="HospitalAtmosphere";hospital.add_child(environment);var e=Environment.new();e.background_mode=Environment.BG_COLOR;e.background_color=Color("151719");e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;e.ambient_light_color=Color("857d6d");e.ambient_light_energy=.35;e.fog_enabled=true;e.fog_light_color=Color("342b24");e.fog_density=.006;environment.environment=e
	var dust=CPUParticles3D.new();dust.name="ReceptionDust";dust.amount=22;dust.lifetime=8;dust.position=Vector3(0,2,-12);dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX;dust.emission_box_extents=Vector3(6,.6,17);dust.gravity=Vector3(0,-.01,0);dust.scale_amount_min=.008;dust.scale_amount_max=.016;var mote=SphereMesh.new();mote.radius=.5;mote.height=1;mote.radial_segments=4;mote.rings=2;dust.mesh=mote;hospital.add_child(dust)
	hospital.set_meta("room_doors",{"Room0":"Room3-1","Room1":"Room7-1","Room2":"Room17-1","Room3":"Room27-1"})
	hospital.set_meta("ambience_beds",[[Vector3(0,2,6),"vent"],[Vector3(-5,2,-3),"machinery"],[Vector3(5,2,-13),"monitor"],[Vector3(0,2,-32),"wind"]])
	hospital.set_meta("hiding_locker_poses",[[Vector3(-8,0,-2),PI/2],[Vector3(8,0,-12),-PI/2],[Vector3(-8,0,-22),PI/2],[Vector3(8,0,-32),-PI/2]]);hospital.set_meta("hiding_bed_poses",[])
func door(id:String,title:String,at:Vector3,angle:float,swing:float) -> void:
	var d=load("res://scenes/door.tscn").instantiate();d.name=id;d.display_name=title;d.position=at;d.rotation.y=angle;d.open_angle=swing;doors.add_child(d)
