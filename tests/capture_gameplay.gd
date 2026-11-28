extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func capture(name: String) -> void:
	for frame in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://validation/"+name+".png")
	print("Captured ",name)
func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://validation")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	main.resume()
	main.player.active = false
	await capture("phase3-reception")
	main.session.inventory.add("admission")
	main.session.inventory.add("security_key")
	main.session.inventory.add("battery",2)
	main.session.ui.inventory()
	await capture("phase3-inventory")
	main.session.ui.document("admission",true)
	await capture("phase3-document")
	main.session.ui.keypad()
	await capture("phase3-keypad")
	main.session.finish(true)
	await capture("phase3-outcome")
	quit()
