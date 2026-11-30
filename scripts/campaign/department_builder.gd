extends RefCounted
## Authoring only. The saved department scene shares the existing material palette.
var p=preload('res://scripts/props.gd').new()
var doors: Node3D
var lights: Node3D
func build(root: Node3D) -> void:
 root.set_script(preload('res://scripts/campaign/department_main.gd'));root.set_meta('chapter_id',2);root.set_meta('chapter_title','THE SURGERY')
 var floor_root=Node3D.new();floor_root.name='HospitalFloor';root.add_child(floor_root)
 var architecture=p.group(floor_root,'Architecture',Vector3.ZERO)
 var furniture=p.group(floor_root,'Furniture',Vector3.ZERO)
 doors=p.group(floor_root,'InteractiveDoors',Vector3.ZERO)
 lights=p.group(floor_root,'Lighting',Vector3.ZERO);lights.set_script(preload('res://scripts/atmosphere.gd'))
 p.group(floor_root,'PlayerSpawn',Vector3(0,.1,8))
 p.box(architecture,'Floor',Vector3(0,-.15,-15),Vector3(18,.3,54),'tile')
 p.box(architecture,'Ceiling',Vector3(0,3.4,-15),Vector3(18,.2,54),'wall')
 for x in [-9,9]:p.box(architecture,'OuterWall',Vector3(x,1.65,-15),Vector3(.2,3.3,54),'wall')
 p.box(architecture,'SouthWall',Vector3(0,1.65,12),Vector3(18,3.3,.2),'wall')
 for x in [-5,5]:p.box(architecture,'NorthWing',Vector3(x,1.65,-42),Vector3(8.5,3.3,.2),'wall')
 p.box(architecture,'ExitLintel',Vector3(0,2.9,-42),Vector3(1.5,.8,.2),'wall')
 p.box(architecture,'VestibuleFloor',Vector3(0,-.15,-43),Vector3(4,.3,3),'tile')
 p.box(architecture,'VestibuleEnd',Vector3(0,1.65,-44.5),Vector3(4,3.3,.2),'wall')
 p.box(architecture,'VestibuleRoof',Vector3(0,3.4,-43),Vector3(4,.2,3),'wall')
 for x in [-2,2]:p.box(architecture,'VestibuleSide',Vector3(x,1.65,-43),Vector3(.2,3.3,3),'wall')
 door('Mainentrance','WARD RETURN / SEALED',Vector3(-.75,0,11.8),0,90)
 door('Emergencyexit','EMERGENCY STAIR',Vector3(-.75,0,-42),0,-90)
 var names=['Surgical reception','Surgical preparation','Operating theatre A','Operating theatre B','Sterilization','Recovery room','Restricted medical storage','Electrical control','Emergency stairwell','Service alcove']
 var mapping: Dictionary={}
 for row in range(5):
  var z=-row*9.0
  for side in [-1,1]:
   var index=row*2+(0 if side==-1 else 1)
   var center=Vector3(side*5.5,0,z)
   p.box(architecture,'RoomEnd',center+Vector3(0,1.65,4.5),Vector3(7,3.3,.2),'wall')
   p.box(architecture,'RoomEnd',center+Vector3(0,1.65,-4.5),Vector3(7,3.3,.2),'wall')
   for dz in [-2.625,2.625]:p.box(architecture,'CorridorWall',Vector3(side*2,1.65,z+dz),Vector3(.2,3.3,3.75),'wall')
   p.box(architecture,'DoorLintel',Vector3(side*2,2.85,z),Vector3(.2,.9,1.5),'wall')
   door('Room'+str(index),names[index],Vector3(side*2,0,z+.75),PI/2,90 if side==-1 else -90)
   p.text(architecture,names[index].to_upper(),Vector3(side*1.86,2.5,z),-side*PI/2,22)
   var room=p.group(furniture,'Room'+str(index),center)
   mapping[str(room.name)]='Room'+str(index)
   p.box(room,'WorkSurface',Vector3(0,.45,1),Vector3(1.5,.9,.8),'metal')
   p.cabinet(room,Vector3(side*2.4,0,-2.5),-side*PI/2,1.4)
   p.papers(room,Vector3(0,.92,1),2)
   if index in [2,3]:operating(room)
   elif index==5:
    p.bed(room,Vector3(-1,0,-1));p.iv(room,Vector3(.1,0,-1))
    for i in range(7):p.box(room,'PrivacyCurtain',Vector3(1.1,.95,-2+i*.42),Vector3(.035,1.8,.38),'fabric',false)
   elif index==4:
    for x in [-1,1]:p.box(room,'Autoclave',Vector3(x,.65,-2),Vector3(1.2,1.3,1.1),'metal');p.text(room,'STERILE / SEALED',Vector3(x,1.3,-1.43),0,13)
   elif index==6:
    for x in [-1.7,1.7]:p.cabinet(room,Vector3(x,0,-2),0,2.2)
   elif index==7:
    for x in [-1.5,0,1.5]:p.box(room,'CircuitCabinet',Vector3(x,1,-2.8),Vector3(1,2,.3),'metal')
   elif index==8:
    for i in range(6):p.box(room,'StairTread',Vector3(-1.8,.1+i*.1,-2+i*.35),Vector3(1.4,.2+i*.2,.35),'tile')
    p.text(room,'DOWN / MORGUE SERVICES',Vector3(0,2,-3),0,24)
   else:p.monitor(room,Vector3(0,.92,1))
   light(center+Vector3(0,3,0),.7,Color('9fbec6'),5.0)
 for z in [8,0,-9,-18,-27,-36,-42]:light(Vector3(0,3,z),.8,Color('91b6c6'),6)
 var sign=p.box(lights,'ExitSign',Vector3(0,2.75,-41.7),Vector3(1.5,.4,.05),'glow',false)
 sign.visible=false;p.text(sign,'STAIRS',Vector3(0,0,.04),0,26)
 var environment=WorldEnvironment.new();environment.name='HospitalAtmosphere';floor_root.add_child(environment)
 var e=Environment.new();e.background_mode=Environment.BG_COLOR;e.background_color=Color('0b151b');e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;e.ambient_light_color=Color('82929a');e.ambient_light_energy=.3;e.fog_enabled=true;e.fog_density=.007;e.fog_light_color=Color('14232b');environment.environment=e
 var dust=CPUParticles3D.new();dust.name='ReceptionDust';dust.amount=24;dust.lifetime=10;dust.position=Vector3(0,2,7);dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX;dust.emission_box_extents=Vector3(4,1,3);dust.gravity=Vector3(0,-.008,0);dust.scale_amount_min=.008;dust.scale_amount_max=.02
 var mote=SphereMesh.new();mote.radius=.5;mote.height=1;mote.radial_segments=4;mote.rings=2;dust.mesh=mote;floor_root.add_child(dust)
 floor_root.set_meta('room_doors',mapping)
 floor_root.set_meta('ambience_beds',[[Vector3(0,2,7),'vent'],[Vector3(-5.5,2,-9),'machinery'],[Vector3(5.5,2,-9),'monitor'],[Vector3(5.5,2,-18),'monitor'],[Vector3(-5.5,2,-18),'vent'],[Vector3(5.5,2,-27),'buzz']])
 floor_root.set_meta('hiding_locker_poses',[[Vector3(-8,0,2),PI/2],[Vector3(8,0,-16),-PI/2],[Vector3(-8,0,-25),PI/2],[Vector3(8,0,-34),-PI/2]])
 floor_root.set_meta('hiding_bed_poses',[])
func door(id: String,title: String,at: Vector3,angle: float,swing: float) -> void:
 var d=load('res://scenes/door.tscn').instantiate();d.name=id;d.display_name=title;d.position=at;d.rotation.y=angle;d.open_angle=swing;doors.add_child(d)
func light(at: Vector3,energy: float,color: Color,radius: float) -> void:
 var l=OmniLight3D.new();l.position=at;l.light_energy=energy;l.light_color=color;l.omni_range=radius;l.shadow_enabled=false;lights.add_child(l)
 p.box(lights,'LampHousing',at+Vector3(0,.15,0),Vector3(1.1,.06,.25),'metal',false)
 p.box(lights,'LampTube',at+Vector3(0,.1,0),Vector3(1,.02,.15),'glow',false)
func operating(room: Node3D) -> void:
 var table=p.group(room,'OperatingTable',Vector3(0,0,-1.2))
 p.box(table,'Base',Vector3(0,.12,0),Vector3(.8,.24,1),'metal')
 p.rod(table,Vector3(0,.5,0),.16,.7,'metal')
 for z in [-.65,0,.65]:p.box(table,'PaddedSection',Vector3(0,.95,z),Vector3(.65,.16,.6),'black')
 for x in [-.55,.55]:p.box(table,'ArmRest',Vector3(x,.95,-.3),Vector3(.4,.1,.55),'black',false)
 p.rod(table,Vector3(0,2.5,0),.035,1.5,'metal');p.box(table,'SurgicalLamp',Vector3(0,1.8,0),Vector3(1.05,.1,.7),'metal',false)
 for x in [-.32,0,.32]:p.box(table,'LampLens',Vector3(x,1.73,0),Vector3(.23,.025,.45),'glow',false)
 p.monitor(room,Vector3(1.6,.75,-1));p.trolley(room,Vector3(-1.7,0,-1))
 p.rod(room,Vector3(2,.65,-2),.17,1.3,'metal');p.rod(room,Vector3(2.45,.65,-2),.17,1.3,'metal')
 p.box(room,'AnesthesiaConsole',Vector3(2.2,1.35,-2),Vector3(1,.2,.6),'linen',false)
 for i in range(4):p.rod(room,Vector3(-1.95+i*.15,1.02,-1),.015,.22,'metal',Vector3(PI/2,0,0))
