extends Node3D
## Non-colliding accents: no scare can close a required physical route.
var game: Node
var p = preload("res://scripts/props.gd").new()
var silhouette: Node3D
var chair: Node3D
var screen: Node3D
var panel: Node3D
var time_left := 0.0
var age := 0.0
var current := ""
var lamp: OmniLight3D
var affected: Dictionary = {}
var door_panel: Node3D

func _ready() -> void:
	silhouette = preload("res://scripts/enemy/patient_model.gd").new()
	add_child(silhouette)
	silhouette.position=Vector3(4.6,0,-20)
	silhouette.hide()
	chair=p.group(self,"AbandonedChair",Vector3(-1.35,0,-14))
	for side in [-1,1]:
		var wheel := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius=0.25; ring.outer_radius=0.29; ring.rings=16; ring.ring_segments=8
		wheel.mesh=ring; wheel.material_override=p.palette.get_material("metal")
		wheel.position=Vector3(side*0.32,0.3,0); wheel.rotation.z=PI/2; chair.add_child(wheel)
	p.box(chair,"Seat",Vector3(0,0.48,0),Vector3(0.58,0.08,0.5),"fabric",false)
	p.box(chair,"Back",Vector3(0,0.8,0.23),Vector3(0.58,0.6,0.08),"fabric",false)
	screen=p.group(self,"MonitorPulse",Vector3(6,1.25,0))
	p.box(screen,"Display",Vector3.ZERO,Vector3(0.4,0.22,0.03),"screen",false)
	p.rod(screen,Vector3(0,-0.22,0),0.02,0.4,"metal")
	p.box(screen,"MonitorBase",Vector3(0,-0.42,0),Vector3(0.3,0.04,0.2),"metal",false)
	panel=p.group(self,"LoosePanel",Vector3(0,2.86,-12))
	p.box(panel,"BentCeiling",Vector3.ZERO,Vector3(0.8,0.03,0.8),"metal",false)
	panel.rotation.z=0.13
	door_panel=p.group(self,"ServiceClosetDoor",Vector3(-7,0,-18))
	p.box(door_panel,"AgedDoor",Vector3(0.35,1,0),Vector3(0.7,2,0.05),"wood",false)
	p.box(door_panel,"Handle",Vector3(0.58,1,-0.06),Vector3(0.05,0.08,0.05),"rust",false)
	for data in [[Vector3(-6,0,-10),"PATIENT 101 / OBSERVATION"],[Vector3(-6,0,-20),"PATIENT 102 / RECOVERY"],[Vector3(6,0,0),"NURSING / NIGHT SHIFT"],[Vector3(6,0,-10),"SERVICE / ELECTRICAL"]]:
		var detail=p.group(self,"RoomIdentity",data[0])
		p.text(detail,data[1],Vector3(0,2.1,0),0,18)
		p.box(detail,"Tray",Vector3(0,0.81,0),Vector3(0.6,0.035,0.4),"metal",false)
		for j in range(3):
			var folder=p.box(detail,"Records",Vector3(-0.15+j*0.1,0.85+j*0.012,0),Vector3(0.24,0.01,0.3),"paper",false)
			folder.rotation.y=j*0.17
	lamp=OmniLight3D.new()
	lamp.position=Vector3(6,1.7,-10); lamp.omni_range=3; lamp.light_energy=0.35
	lamp.light_color=Color(1,0.57,0.25); lamp.shadow_enabled=false; add_child(lamp)

func present(id: String) -> void:
	current=id; time_left=3.5; age=0
	if id in ["doorway_silhouette","report_echo"]:
		silhouette.position=Vector3(0,0,-19) if id=="doorway_silhouette" else Vector3(4.6,0,-20)
		silhouette.show()
	if id in ["corridor_flicker","room_light_out","emergency_dip"]:
		# Slow single dip, never strobing. Reduced flashing keeps static lamps.
		if not game.main.player.reduced_flashing:
			lamp.light_energy=0.05
			var nearest: OmniLight3D
			var distance := INF
			var sources: Array=game.power_lights if id=="emergency_dip" else game.main.hospital.get_node("Lighting").get_children()+game.power_lights
			for light in sources:
				if light is OmniLight3D and light.visible:
					var d: float = light.global_position.distance_to(game.main.player.global_position)
					if d<distance: nearest=light; distance=d
			if nearest:
				affected[nearest]=nearest.light_energy

func _process(delta: float) -> void:
	if not game.main.player.active: return
	if time_left<=0: return
	age+=delta; time_left-=delta
	for light in affected:
		if is_instance_valid(light):
			light.light_energy=maxf(0.12,float(affected[light])*(1.0-sin(clampf(age/3.5,0,1)*PI)*0.75))
	if current=="wheelchair_roll": chair.position.z=-14+sin(minf(age/3.5,1)*PI)*0.35
	if current=="monitor_awakes": screen.scale=Vector3.ONE*(1+sin(age*2)*0.015)
	if current=="distant_door": panel.rotation.z=0.13+sin(age*2)*0.045
	if current=="distant_door": door_panel.rotation.y=lerpf(-0.8,0,minf(1,age))
	if time_left<=0: reset()

func reset() -> void:
	silhouette.hide(); chair.position.z=-14; screen.scale=Vector3.ONE
	lamp.light_energy=0.35; current=""; time_left=0
	for light in affected:
		if is_instance_valid(light): light.light_energy=affected[light]
	affected.clear()
	door_panel.rotation.y=0
