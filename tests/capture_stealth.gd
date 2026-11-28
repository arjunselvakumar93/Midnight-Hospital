extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func capture(title: String) -> void:
	for i in range(10):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://validation/"+title+".png")
	print("Captured ",title)
func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://validation")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	main.resume()
	main.player.active = false
	main.session.enemy.activate()
	main.session.enemy.paused = true
	main.session.enemy.position = Vector3(0,0.05,-21)
	main.session.enemy.rotation.y = PI
	main.player.position = Vector3(0,0.05,-17)
	main.player.camera.look_at(Vector3(0,1.6,-21))
	await capture("phase4-patient")
	main.player.position = Vector3(-5,0.05,-6)
	main.player.camera.look_at(Vector3(-7.8,1.1,-6))
	await capture("phase4-locker")
	main.player.position = main.session.hiding.spots[0].approach_position()
	main.session.hiding.toggle(main.session.hiding.spots[0])
	for i in range(40):
		await physics_frame
	await capture("phase4-hidden")
	main.session.hiding.exit()
	for i in range(40):
		await physics_frame
	main.player.damage_recovery = 0
	main.player.take_damage(100)
	await capture("phase4-death")
	quit()
