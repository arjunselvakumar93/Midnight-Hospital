extends SceneTree
## Reproducible browser nav asset: build from real collision before exporting.
func _initialize() -> void:
	call_deferred("bake")
func bake() -> void:
	var args=OS.get_cmdline_user_args()
	var scene_path=args[0] if args.size()>0 else "res://scenes/main.tscn"
	var output=args[1] if args.size()>1 else "res://resources/web_navigation.res"
	var main = load(scene_path).instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	var mesh: NavigationMesh = main.session.navigation.navigation_mesh
	if not mesh or mesh.get_polygon_count()==0:
		push_error("Cannot export empty browser navigation")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute("res://resources")
	var result := ResourceSaver.save(mesh,output)
	print("Baked browser navigation polygons: ",mesh.get_polygon_count(),"; save result ",result)
	main.queue_free()
	await process_frame
	await physics_frame
	quit(result)
