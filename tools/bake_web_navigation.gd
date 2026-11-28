extends SceneTree
## Reproducible browser nav asset: build from real collision before exporting.
func _initialize() -> void:
	call_deferred("bake")
func bake() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	var mesh: NavigationMesh = main.session.navigation.navigation_mesh
	if not mesh or mesh.get_polygon_count()==0:
		push_error("Cannot export empty browser navigation")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute("res://resources")
	var result := ResourceSaver.save(mesh,"res://resources/web_navigation.res")
	print("Baked browser navigation polygons: ",mesh.get_polygon_count(),"; save result ",result)
	quit(result)
