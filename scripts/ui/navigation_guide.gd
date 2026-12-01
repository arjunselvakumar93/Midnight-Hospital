extends Node
## Optional objective routing and an authored-data schematic map. No lights or shaders.
const CHAPTER_NAMES := ["The Awakening", "The Surgery", "The Forgotten", "Project Midnight", "Before Sunrise"]
const ROOM_NAMES := {
	1: {"Securityoffice":"Security Office", "Nursestation":"Nurse Station", "Patient101":"Patient 101", "Patient102":"Patient 102", "Patient103":"Patient 103", "Utilitystorage":"Utility Storage"},
	2: {"Room0":"Surgical Reception", "Room1":"Surgical Preparation", "Room2":"Operating Theatre A", "Room3":"Operating Theatre B", "Room4":"Sterilization", "Room5":"Recovery Room", "Room6":"Restricted Medical Storage", "Room7":"Electrical Control", "Room8":"Emergency Stairwell", "Room9":"Service Alcove"},
	3: {"Room0":"Morgue Reception", "Room1":"Cold Storage", "Room2":"Examination Room", "Room3":"Refrigerated Chambers", "Room4":"Maintenance Workshop", "Room5":"Service Corridor", "Room6":"Generator Room", "Room7":"Restricted Tunnel"},
	4: {"Room0":"Observation Control", "Room1":"Consent Archive", "Room2":"Signal Lab", "Room3":"Neural Cradle", "Room4":"Isolation Theater", "Room5":"Analysis Suite", "Room6":"Restricted Records", "Room7":"Containment Lift"},
	5: {"Room0":"Containment", "Room1":"Staff Records", "Room2":"Evacuation Control", "Room3":"Surface Lift", "Room3-1":"Service A", "Room7-1":"Service B", "Room17-1":"Service A", "Room27-1":"Service B"}
}
const MAP_BOUNDS := {1: Vector4(-9,-27,9,13), 2:Vector4(-9,-45,9,13), 3:Vector4(-9,-44,9,10), 4:Vector4(-9,-44,9,10), 5:Vector4(-9,-50,9,11)}

var game: Node
var route_enabled := true
var markers_enabled := true
var map_detail := "Explored"
var route_requested := false
var map_open := false
var route_points: PackedVector3Array = []
var route_markers: Array[MeshInstance3D] = []
var route_root: Node3D
var overlay: Control
var destination_label: Label
var map_panel: PanelContainer
var map_canvas: Control
var map_caption: Label
var map_rooms: Array = []
var map_doors: Array = []
var explored: Dictionary = {}
var current_destination := Vector3.ZERO
var current_target_id := ""
var current_instruction := ""
var last_route_update := -100.0
var last_route_player := Vector3.INF
var last_map_update := -100.0
var route_generation := 0
var explored_loaded := false

func _ready() -> void:
	name = "NavigationGuide"
	route_root = Node3D.new(); route_root.name = "RouteMarkers"; add_child(route_root)
	var marker := MeshInstance3D.new(); marker.name = "BatchedRouteArrows"
	var material := StandardMaterial3D.new(); material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.35,0.68,0.62,0.64); material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true; material.emission = Color(0.08,0.2,0.17); marker.material_override = material
	marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; marker.hide(); route_root.add_child(marker); route_markers.append(marker)
	build_overlay()
	call_deferred("apply_preferences")

func make_chevron() -> Mesh:
	var vertices := PackedVector3Array([Vector3(-.14,.018,-.13),Vector3(0,.018,.12),Vector3(.14,.018,-.13),Vector3(-.14,.018,-.13),Vector3(.14,.018,-.13),Vector3(.07,.018,-.16),Vector3(.07,.018,-.16),Vector3(.14,.018,-.13),Vector3(0,.018,-.20),Vector3(0,.018,-.20),Vector3(-.14,.018,-.13),Vector3(-.07,.018,-.16)])
	var arrays := []; arrays.resize(Mesh.ARRAY_MAX); arrays[Mesh.ARRAY_VERTEX] = vertices
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays); return mesh

func build_overlay() -> void:
	overlay = Control.new(); overlay.name = "NavigationOverlay"; overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(overlay)
	destination_label = Label.new(); destination_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	destination_label.position = Vector2(-380,24); destination_label.custom_minimum_size = Vector2(350,0)
	destination_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; destination_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	destination_label.add_theme_font_size_override("font_size",16); destination_label.add_theme_color_override("font_color",Color("b8d0c8")); overlay.add_child(destination_label)
	var map_center := CenterContainer.new(); map_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); overlay.add_child(map_center)
	map_panel = PanelContainer.new(); map_panel.custom_minimum_size = Vector2(640,570); map_panel.visible = false; map_center.add_child(map_panel)
	var column := VBoxContainer.new(); map_panel.add_child(column)
	map_caption = Label.new(); map_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; column.add_child(map_caption)
	map_canvas = Control.new(); map_canvas.custom_minimum_size = Vector2(590,470); map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_canvas.draw.connect(_draw_map); column.add_child(map_canvas)
	var close := Button.new(); close.text = "Close [M / Esc]"; close.pressed.connect(close_map); column.add_child(close)
	var style := StyleBoxFlat.new(); style.bg_color=Color(0.018,0.03,0.032,0.97); style.border_color=Color(0.28,0.43,0.38); style.set_border_width_all(1); style.set_content_margin_all(18)
	map_panel.add_theme_stylebox_override("panel",style)
	var size := get_viewport().get_visible_rect().size
	map_panel.custom_minimum_size = Vector2(minf(640,size.x-28),minf(570,size.y-28))
	get_viewport().size_changed.connect(func():
		var viewport_size := get_viewport().get_visible_rect().size
		map_panel.custom_minimum_size=Vector2(minf(640,viewport_size.x-28),minf(570,viewport_size.y-28)))

func _input(event: InputEvent) -> void:
	if not game or not is_instance_valid(game.session): return
	if event.is_action_pressed("hospital_map") and game.started and (game.player.active or map_open) and not game.mvp.intro_active and not game.session.ended:
		if map_open: close_map()
		elif game.session.ui.mode.is_empty() and not game.find_child("JournalMenu",true,false).is_visible: open_map()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("route_toggle") and game.started and not game.mvp.intro_active and not game.session.ended:
		route_requested = not route_requested; recalculate(true); refresh_visibility(); get_viewport().set_input_as_handled()
	elif event.is_action_pressed("request_hint") and game.started and not game.mvp.intro_active and not game.session.ended:
		game.session.objective_guide.request_hint(); game.update_hud(); get_viewport().set_input_as_handled()
	elif map_open and event.is_action_pressed("pause"):
		close_map(); get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if not game or not is_instance_valid(game.session): return
	if not explored_loaded:
		load_explored(); explored_loaded=true
	if game.session.ended or game.mvp.intro_active:
		if map_open: close_map()
		route_root.hide(); destination_label.hide(); return
	if not game.player.active and not map_open:
		route_root.hide(); destination_label.hide(); return
	var guide = game.session.objective_guide
	var data: Dictionary = guide.objective_metadata(game.session)
	var target: Vector3 = data.target
	if data.instruction != current_instruction or str(data.target_id) != current_target_id or target.distance_to(current_destination) > .25:
		current_instruction = str(data.instruction); current_target_id = str(data.target_id); current_destination = target
		recalculate(true)
	var player_position: Vector3 = game.player.global_position
	if player_position.distance_to(last_route_player) > 2.0 and Time.get_ticks_msec()/1000.0-last_route_update >= .8:
		recalculate(false)
	var room := str(data.destination)
	for door in get_tree().get_nodes_in_group("doors"):
		if door.global_position.distance_to(player_position) < 7.0:
			var room_name: String = ROOM_NAMES.get(game.session.objective_guide.chapter,{}).get(door.name,door.display_name)
			if not room_name.is_empty() and not explored.has(room_name):
				explored[room_name]=true; persist_explored(room_name)
	if markers_enabled and not map_open:
		destination_label.show()
		var delta: Vector3 = target-player_position; delta.y=0
		var direction := "ahead" if delta.dot(-game.player.global_transform.basis.z) > 0 else "behind"
		var interaction := str(data.interaction)
		destination_label.text = "%s\n%s  /  %.0f m  /  %s" % [str(data.chapter).to_upper(),room,player_position.distance_to(target),direction]
		if player_position.distance_to(target) < 3.2 and not interaction.is_empty(): destination_label.text += "\nE  %s" % interaction
	else: destination_label.hide()
	refresh_visibility()
	if map_open and Time.get_ticks_msec()/1000.0-last_map_update >= .2:
		last_map_update=Time.get_ticks_msec()/1000.0; map_canvas.queue_redraw()

func recalculate(force: bool) -> void:
	if not game or not is_instance_valid(game.session) or not game.session.navigation.synchronized: return
	var now := Time.get_ticks_msec()/1000.0
	if not force and now-last_route_update < .8: return
	last_route_update=now; last_route_player=game.player.global_position
	var nav_map: RID = game.get_world_3d().navigation_map
	var start := NavigationServer3D.map_get_closest_point(nav_map,game.player.global_position)
	var finish := NavigationServer3D.map_get_closest_point(nav_map,current_destination)
	var direct := NavigationServer3D.map_get_path(nav_map,start,finish,true)
	if direct.size()<2:
		hide_route(); return
	var safe_target := current_destination
	var guide = game.session.objective_guide
	var metadata: Dictionary=guide.objective_metadata(game.session)
	var lock: Node=metadata.get("locked_door")
	if is_instance_valid(lock) and lock.global_position.distance_to(game.player.global_position) > .8:
		safe_target=lock.global_position
	var lock_point := NavigationServer3D.map_get_closest_point(nav_map,safe_target)
	var path := NavigationServer3D.map_get_path(nav_map,start,lock_point,true) if safe_target != current_destination else direct
	if path.size()<2: hide_route(); return
	route_points=path; route_generation+=1
	var vertices:=PackedVector3Array()
	var samples:=sample_path(route_points,1.35,24)
	for i in range(samples.size()-1):
		var point:Vector3=route_root.to_local(samples[i]+Vector3.UP*.045)
		var next:Vector3=route_root.to_local(samples[i+1]+Vector3.UP*.045)
		var direction:=next-point; direction.y=0
		if direction.length_squared()<.0001: continue
		direction=direction.normalized(); var side:=Vector3(direction.z,0,-direction.x)*.115
		var tip:=point+direction*.19; var back:=point-direction*.14
		vertices.append_array(PackedVector3Array([tip,back+side,back-side]))
	var arrays:=[]; arrays.resize(Mesh.ARRAY_MAX); arrays[Mesh.ARRAY_VERTEX]=vertices
	var mesh:=ArrayMesh.new()
	if not vertices.is_empty(): mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	route_markers[0].mesh=mesh
	route_markers[0].visible=vertices.size()>0

func sample_path(path: PackedVector3Array, spacing: float, limit: int) -> PackedVector3Array:
	var result:=PackedVector3Array()
	if path.size()<2:return result
	var distance_to_next:=0.0
	result.append(path[0])
	for i in range(path.size()-1):
		var start:Vector3=path[i];var finish:Vector3=path[i+1];var length:=start.distance_to(finish)
		if length<=.001:continue
		var traveled:=spacing-distance_to_next
		while traveled<length and result.size()<limit:
			result.append(start.lerp(finish,traveled/length));traveled+=spacing
		distance_to_next=fposmod(distance_to_next+length,spacing)
		if result.size()>=limit:break
	if result.size()<limit:result.append(path[-1])
	return result

func hide_route() -> void:
	route_points=PackedVector3Array()
	if not route_markers.is_empty():route_markers[0].hide()

func refresh_visibility() -> void:
	var route_visible: bool = route_requested and game.player.active and not game.mvp.intro_active and not game.session.ended and not map_open
	route_root.visible=route_visible
	if not route_visible:
		if not route_markers.is_empty():route_markers[0].hide()
	elif route_points.size()>1 and not route_markers.is_empty():
		route_markers[0].show()

func apply_preferences() -> void:
	if not game or not game.mvp: return
	route_enabled=game.mvp.route_enabled; markers_enabled=game.mvp.markers_enabled; map_detail=game.mvp.map_detail
	route_requested=route_enabled
	if game.session and is_instance_valid(game.session): recalculate(true)
	refresh_visibility()

func open_map() -> void:
	map_open=true; map_panel.show(); route_root.hide(); map_caption.text="%s  /  %s\n%s\nSchematic from authored room and door metadata. Doors marked locked are impassable." % [CHAPTER_NAMES[clampi(int(game.get_meta("chapter_id",1))-1,0,4)].to_upper(),str(game.session.objective_guide.objective_metadata(game.session).destination).to_upper(),game.session.objective()]
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE; game.set_simulation(false); rebuild_map_data(); map_canvas.queue_redraw()

func close_map() -> void:
	if not map_open: return
	map_open=false; map_panel.hide()
	if game.started and not game.session.ended:
		game.resume()
	refresh_visibility()

func rebuild_map_data() -> void:
	map_rooms.clear(); map_doors.clear()
	var chapter: int=game.session.objective_guide.chapter
	for door in get_tree().get_nodes_in_group("doors"):
		var name: String=ROOM_NAMES.get(chapter,{}).get(door.name,"")
		if name.is_empty() and door.name in ["Mainentrance","Emergencyexit"]: name=door.display_name
		if name.is_empty(): continue
		if map_detail=="Minimal" and not explored.has(name) and door.name not in ["Mainentrance","Emergencyexit"] and door.name!=current_target_id: continue
		if map_detail=="Explored" and not explored.has(name) and door.name not in ["Mainentrance","Emergencyexit"] and door.global_position.distance_to(game.player.global_position)>10 and door.name!=current_target_id and not door.locked: continue
		map_doors.append({"name":name,"position":door.global_position,"locked":door.locked,"id":door.name})
	for id in ROOM_NAMES.get(chapter,{}):
		var room_name: String=ROOM_NAMES[chapter][id]
		var shown: bool = map_detail=="Full" or explored.has(room_name) or id==current_target_id
		for entry in map_doors:
			if entry.id==id: shown=true
		if not shown: continue
		var center := room_center(chapter,id)
		var unlocked := true
		for entry in map_doors:
			if entry.id==id: unlocked=not entry.locked
		map_rooms.append({"name":room_name,"position":center,"unlocked":unlocked,"explored":explored.has(room_name)})

func room_center(chapter: int,id: String) -> Vector3:
	if chapter==1:
		var positions={"Securityoffice":Vector3(-5.5,0,0),"Patient101":Vector3(-5.5,0,-9),"Patient102":Vector3(-5.5,0,-19),"Nursestation":Vector3(5.5,0,0),"Utilitystorage":Vector3(5.5,0,-9),"Patient103":Vector3(5.5,0,-19)}
		return positions.get(id,Vector3.ZERO)
	if chapter==5:
		if id in ["Room0","Room1","Room2","Room3"]:
			var central_index:=id.trim_prefix("Room").to_int()
			return Vector3(0,0,4-central_index*10)
		var match_room:=RegEx.new();match_room.compile("Room(\\d+)")
		var found:=match_room.search(id)
		if found: return Vector3(-5 if id.ends_with("-1") else 5,0,4-found.get_string(1).to_int())
	var index := id.trim_prefix("Room").to_int()
	var z: float = -floor(float(index)/2.0)*9.0 if chapter==2 else 1.0-floor(float(index)/2.0)*9.0
	return Vector3(-5.5 if index%2==0 else 5.5,0,z) if chapter in [2,3,4] else Vector3.ZERO

func _draw_map() -> void:
	if not map_open or not is_instance_valid(game): return
	var width := map_canvas.size.x; var height := map_canvas.size.y
	var bounds: Vector4=MAP_BOUNDS.get(game.session.objective_guide.chapter,MAP_BOUNDS[1])
	var margin:=Vector2(45,28); var scale:=minf((width-margin.x*2)/(bounds.z-bounds.x),(height-margin.y*2)/(bounds.w-bounds.y))
	var origin:=Vector2((width-(bounds.z-bounds.x)*scale)*.5,(height-(bounds.w-bounds.y)*scale)*.5)
	var corridor_top: Vector2=world_to_map(Vector3(0,0,bounds.w),origin,bounds,scale); var corridor_bottom: Vector2=world_to_map(Vector3(0,0,bounds.y),origin,bounds,scale)
	map_canvas.draw_rect(Rect2(Vector2(corridor_top.x-9,corridor_top.y),Vector2(18,corridor_bottom.y-corridor_top.y)),Color(0.14,0.2,0.2))
	for z in [-5,-14,-23,-32,-41]:
		if z<bounds.y or z>bounds.w: continue
		var point: Vector2=world_to_map(Vector3(0,0,z),origin,bounds,scale); map_canvas.draw_line(point+Vector2(-9,0),point+Vector2(9,0),Color(0.3,0.38,0.35),1.0)
	for room in map_rooms:
		if game.session.objective_guide.chapter==5 and room.name in ["Containment","Staff Records","Evacuation Control","Surface Lift"]: continue
		var room_point: Vector3=room.position
		var corridor_point: Vector2=world_to_map(Vector3(0,0,room_point.z),origin,bounds,scale)
		var room_screen: Vector2=world_to_map(room_point,origin,bounds,scale)
		map_canvas.draw_line(corridor_point,room_screen,Color(0.26,0.34,0.32),1)
	for room in map_rooms:
		var point: Vector2=world_to_map(room.position,origin,bounds,scale); var tint:=Color(0.12,0.24,0.22,0.94) if room.explored else Color(0.06,0.11,0.11,0.94)
		map_canvas.draw_rect(Rect2(point-Vector2(31,12),Vector2(62,24)),tint)
		map_canvas.draw_rect(Rect2(point-Vector2(31,12),Vector2(62,24)),Color(0.34,0.48,0.42),false,1)
		map_canvas.draw_string(ThemeDB.fallback_font,point+Vector2(-29,4),room.name.left(11),HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color(0.78,0.83,0.78))
	for entry in map_doors:
		var point: Vector2=world_to_map(entry.position,origin,bounds,scale); var color:=Color(0.85,0.34,0.27) if entry.locked else Color(0.47,0.72,0.59)
		map_canvas.draw_circle(point,4,color)
	var objective: Dictionary=game.session.objective_guide.objective_metadata(game.session); var destination: Vector2=world_to_map(objective.target,origin,bounds,scale)
	map_canvas.draw_circle(destination,7,Color(0.95,0.73,0.35)); map_canvas.draw_arc(destination,9,0,TAU,20,Color(0.95,0.73,0.35),1.5)
	var player_point: Vector2=world_to_map(game.player.global_position,origin,bounds,scale); map_canvas.draw_circle(player_point,5,Color(0.4,0.8,0.92))
	var heading: Vector3=-game.player.global_transform.basis.z; map_canvas.draw_line(player_point,player_point+Vector2(heading.x,-heading.z)*15,Color(0.4,0.8,0.92),2)
	if route_points.size()>1 and (route_requested or map_open):
		var points:=PackedVector2Array(); for point in route_points: points.append(world_to_map(point,origin,bounds,scale))
		map_canvas.draw_polyline(points,Color(0.4,0.76,0.65,0.85),2)
	map_canvas.draw_string(ThemeDB.fallback_font,Vector2(8,height-8),"Blue: you   Gold: objective   Red: locked door   Green: unlocked / explored",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("b9c8c0"))

func persist_explored(room_name: String) -> void:
	var file:=ConfigFile.new()
	preload("res://scripts/platform/persistent_store.gd").load_config(file,"user://settings.cfg")
	var chapter_key="chapter_"+str(game.session.objective_guide.chapter)
	var rooms: Array=file.get_value("guidance_explored",chapter_key,[])
	if room_name not in rooms: rooms.append(room_name)
	file.set_value("guidance_explored",chapter_key,rooms)
	preload("res://scripts/platform/persistent_store.gd").save_config(file,"user://settings.cfg")

func load_explored() -> void:
	if not game or not game.session: return
	var file:=ConfigFile.new()
	if preload("res://scripts/platform/persistent_store.gd").load_config(file,"user://settings.cfg")!=OK:return
	var chapter_key="chapter_"+str(game.session.objective_guide.chapter)
	var rooms: Variant=file.get_value("guidance_explored",chapter_key,[])
	if rooms is Array:
		for room in rooms:
			if room is String: explored[room]=true

func world_to_map(world: Vector3, origin: Vector2, bounds: Vector4, scale: float) -> Vector2:
	return origin+Vector2((world.x-bounds.x)*scale,(bounds.w-world.z)*scale)
