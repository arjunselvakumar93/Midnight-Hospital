extends SceneTree
## Graphical render inspection; writes screenshots without altering the game scene.
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	main.resume()
	main.player.active = false
	for d in get_nodes_in_group("doors"):
		if not d.locked:
			d.leaf.rotation.y = deg_to_rad(d.open_angle)
			d.target_angle = d.leaf.rotation.y
	DirAccess.make_dir_recursive_absolute("res://validation")
	var views := [Vector3(0,0.1,10),Vector3(0,0.1,-3),Vector3(-3.4,0.1,-7),Vector3(3.8,0.1,2)]
	var rotations := [Vector3(-0.06,0.35,0),Vector3(0,0,0),Vector3(-0.08,0.65,0),Vector3(-0.08,-0.6,0)]
	for i in range(views.size()):
		main.player.position = views[i]
		main.player.rotation = Vector3.ZERO
		main.player.camera.rotation = rotations[i]
		for frame in range(10):
			await process_frame
		await RenderingServer.frame_post_draw
		var result := root.get_texture().get_image().save_png("res://validation/view_"+str(i)+".png")
		print("Screenshot ",i," result ",result)
	main.menu.show()
	main.set_simulation(false)
	for frame in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://validation/menu.png")
	quit()
