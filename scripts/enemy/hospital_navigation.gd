extends NavigationRegion3D
## Bake static collision once per session; swinging doors remain physical obstacles.
var cache_path := "res://resources/web_navigation.res"
var prefer_cache := false
var polygon_total := 0
var synchronized := false

func _physics_process(_delta: float) -> void:
	if not synchronized:
		var map := get_world_3d().navigation_map
		if NavigationServer3D.map_get_iteration_id(map)>0:
			var probe:=Vector3(0,0,-12)
			var closest:=NavigationServer3D.map_get_closest_point(map,probe)
			var owner:=NavigationServer3D.map_get_closest_point_owner(map,probe)
			synchronized = owner==get_region_rid() and closest.distance_to(probe)<1.0
func build(main: Node3D) -> void:
	name = "HospitalNavigation"
	if (OS.has_feature("web") or prefer_cache) and ResourceLoader.exists(cache_path):
		var cached := load(cache_path) as NavigationMesh
		if cached:
			NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map,cached.cell_size)
			NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map,cached.cell_height)
			navigation_mesh = cached
			polygon_total = cached.get_polygon_count()
			NavigationServer3D.map_force_update(get_world_3d().navigation_map)
			return
		if OS.has_feature("web"):
			push_error("Missing browser navigation. Run tools/bake_web_navigation.gd before export.")
			return
	if OS.has_feature("web"):
		push_error("Missing browser navigation. Run tools/bake_web_navigation.gd before export.")
		return
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = 1
	mesh.agent_radius = 0.3
	mesh.agent_height = 2.2
	mesh.agent_max_climb = 0.2
	mesh.cell_size = 0.15
	mesh.cell_height = 0.1
	mesh.agent_max_slope = 35
	var door_poses: Dictionary = {}
	for door in main.get_tree().get_nodes_in_group("doors"):
		door_poses[door] = door.leaf.rotation.y
		if door.name != "Mainentrance":
			door.leaf.rotation.y = deg_to_rad(door.open_angle)
	var geometry := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh,geometry,main)
	for door in door_poses:
		door.leaf.rotation.y = door_poses[door]
	NavigationServer3D.bake_from_source_geometry_data(mesh,geometry)
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map,mesh.cell_size)
	NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map,mesh.cell_height)
	navigation_mesh = mesh
	polygon_total = mesh.get_polygon_count()
	NavigationServer3D.map_force_update(get_world_3d().navigation_map)
