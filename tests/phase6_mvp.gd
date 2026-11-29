extends SceneTree
var checks := 0
var failures := 0
func check(value: bool, text: String) -> void:
	checks+=1
	if value: print("PASS: ",text)
	else: failures+=1; push_error("FAIL: "+text)
func frames(count: int = 3) -> void:
	for i in range(count): await physics_frame
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main); current_scene=main
	await frames(8)
	var run=main.mvp
	var game=main.session
	var save=run.saves
	save.save_path="user://phase6-integrity-test.json"
	run.settings_path="user://phase6-settings-test.cfg"
	save.clear()
	var Store=load("res://scripts/platform/persistent_store.gd")
	check(Store.accepted(true) and Store.accepted(1) and not Store.accepted(0) and not Store.accepted(null),"Browser bridge boolean variants handled safely")
	check(game.director.zone_at(Vector3(-6,0,-20))=="patient" and game.director.zone_at(Vector3(6,0,1))=="nurse","Room 102 and nursing station use correct atmosphere zones")
	check(game.enemy.model.knees[0].name=="Shin" and game.enemy.model.wrists[0].get_parent().name=="Elbow","Animation joints carry lower limbs and hands")
	check(run.interface.page=="home" and main.menu.visible,"Professional main menu opens without starting gameplay")
	check(not save.available(),"Continue unavailable before checkpoint")
	check(run.batches.source_count>100 and run.batches.batches.size()<run.batches.source_count,"Static furniture batched in local cells")
	var collision_count=get_nodes_in_group("doors").size()
	run.batches.set_enabled(false)
	check(run.batches.originals[0].visible,"Original geometry available for profiling comparison")
	run.batches.set_enabled(true)
	check(not run.batches.originals[0].visible and get_nodes_in_group("doors").size()==collision_count,"Batching retains gameplay bodies")
	for difficulty in run.Difficulty.PROFILES:
		run.difficulty=difficulty; main.restart(false)
		run.Difficulty.apply(game,difficulty); run.Difficulty.supplies(game,difficulty)
		check(game.enemy.attack_damage==run.Difficulty.PROFILES[difficulty].damage,"Difficulty damage "+difficulty)
		check(game.main.player.battery_drain_multiplier==run.Difficulty.PROFILES[difficulty].drain,"Difficulty resource rate "+difficulty)
		var mandatory=true
		for item in game.objects:
			if item.item_id in ["security_key","fuse","access_card","admission","experiment"] and item.taken: mandatory=false
		check(mandatory,"Mandatory progression preserved on "+difficulty)
		var available=game.objects.filter(func(item): return item.item_id in ["battery","medkit"] and not item.taken).size()
		check((available==2 if difficulty=="Nightmare" else available==4) and (game.inventory.count("battery")==1 if difficulty=="Story" else game.inventory.count("battery")==0),"Difficulty supply availability "+difficulty)
	check(run.Difficulty.PROFILES.Story.detection<run.Difficulty.PROFILES.Normal.detection and run.Difficulty.PROFILES.Nightmare.detection>run.Difficulty.PROFILES.Normal.detection,"Detection profiles are explicitly ordered")
	run.difficulty="Normal"; main.restart(false)
	run.begin_new("Normal")
	check(run.intro_active and not main.player.active,"New Game begins paused skippable opening")
	run.finish_intro()
	check(not run.intro_active and main.player.active,"Skip opening grants control")
	run.stats.damage=12; run.stats.resources=2
	run.interface.new_game(); main.restart(false)
	check(run.stats.damage==0 and run.stats.resources==0 and run.interface.page=="home","Restart clears statistics and pause rebuilds home menu")
	main.resume()
	run.autosave=false
	await frames()
	main.player.health=71; main.player.battery=43
	for item in game.objects:
		if item.item_id in ["security_key","admission","experiment","access_card","battery","fuse"]:
			game.collect(item.item_id); item.taken=true
			if item.kind in ["drawer","cabinet"]: item.get_node("Contents").hide()
			else: item.hide(); item.collision_layer=0
	game.flags.security_open=true; game.flags.ward_unlocked=true
	game.inventory.consume("fuse"); game.flags.fuse_inserted=true; game.flags.power=true
	game.enemy.activate(); game.enemy.change_state("Chase")
	game.director.trigger("corridor_flicker",false)
	game.get_door("Securityoffice").locked=false
	game.get_door("Patient103").locked=false
	game.elapsed=123.5
	main.player.position=Vector3(0,0.1,-8)
	var objective=game.objective()
	var contents=game.inventory.contents.duplicate(true)
	check(save.write_checkpoint(),"Checkpoint writes with checksum and atomic replacement")
	var data=save.capture()
	check(save.validate(data),"Full snapshot validates")
	check(save.available(),"Continue becomes available")
	for mutation in ["version","health","battery","inventory","position","flags"]:
		var invalid=data.duplicate(true)
		match mutation:
			"version": invalid.version=999
			"health": invalid.health=-1
			"battery": invalid.battery=INF
			"inventory": invalid.inventory={"unknown_item":1}
			"position": invalid.position=[999,0,0]
			"flags": invalid.flags={"power":true,"fuse_inserted":false}
		check(not save.validate(invalid),"Invalid save rejected: "+mutation)
	main.restart(false)
	check(save.restore(),"Checkpoint restores through normal lifecycle")
	check(game.inventory.contents==contents,"Inventory including consumed fuse restored without duplication")
	check(main.player.health==71 and main.player.battery<=43,"Health and battery restored")
	check(main.player.position.distance_to(Vector3(0,0.1,-8))<0.7,"Safe player location restores away from reception")
	check(game.flags.power and game.flags.fuse_inserted and game.objective()==objective,"Power, puzzle and derived objective restored")
	check(not game.get_door("Securityoffice").locked and not game.get_door("Patient103").locked,"Unlocked doors restored")
	check(game.enemy.state=="Search" and game.enemy.grace>0,"Combat checkpoint restores to search with grace")
	check(game.director.triggered.has("corridor_flicker") and not game.director.trigger("corridor_flicker",false),"One-time horror memory persists")
	check(absf(game.elapsed-123.5)<0.2,"Active timeline time persists")
	check(not game.objects.filter(func(item): return item.item_id=="fuse")[0].get_node("Contents").visible,"Consumed world contents remain absent")
	check(save.restore() and game.inventory.contents==contents,"Repeated Continue does not duplicate items")
	var original=save.read_file(save.save_path)
	save.memory.clear()
	check(save.restore(),"Disk snapshot restores without memory cache")
	var file=FileAccess.open(save.save_path,FileAccess.WRITE)
	file.store_string("{broken"); file.close()
	save.memory.clear()
	check(save.read_file(save.save_path).is_empty(),"Truncated JSON safely rejected")
	var health_before=main.player.health
	check(not save.restore() and main.player.health==health_before,"Invalid save cannot partially mutate game state")
	save.clear(); main.player.health=60
	var first_write=save.write_checkpoint()
	main.player.health=52
	var second_write=save.write_checkpoint()
	check(first_write and second_write,"Repeated writes preserve a backup")
	file=FileAccess.open(save.save_path,FileAccess.WRITE); file.store_string("broken"); file.close(); save.memory.clear()
	check(save.restore() and main.player.health==60,"Valid backup recovers a damaged primary checkpoint")
	main.player.health=49
	check(save.write_checkpoint() and save.read_file(save.save_path+".bak").get("health")==60,"New write preserves valid backup when primary was corrupt")
	save.memory=original.duplicate(true)
	save.simulate_failure=true
	check(not save.write_checkpoint() and not save.memory.is_empty() and not save.error.is_empty(),"Unavailable storage retains session checkpoint and reports limitation")
	save.simulate_failure=false
	for quality in ["Low","Medium","High"]:
		run.quality=quality; run.apply_quality()
		check(is_equal_approx(main.get_viewport().scaling_3d_scale,{"Low":0.65,"Medium":0.85,"High":1.0}[quality]),"Quality render scale "+quality)
	check(main.player.flashlight.shadow_enabled,"High retains flashlight shadows")
	run.invert_y=true; run.subtitles=false; run.reduced_shake=true; run.brightness=1.1
	run.save_preferences(); run.invert_y=false; run.subtitles=true; run.load_preferences(); run.apply_quality()
	check(run.invert_y and not run.subtitles and main.player.reduced_shake,"Accessibility preferences persist to isolated test settings")
	check(is_equal_approx(run.brightness,1.1),"Brightness preference persists")
	var old_master=game.feedback.volumes.Master
	game.feedback.set_volume("Master",0.42); run.save_preferences()
	var saved_settings=ConfigFile.new(); saved_settings.load(run.settings_path)
	check(is_equal_approx(float(saved_settings.get_value("audio","Master",0)),0.42) and saved_settings.get_value("presentation","invert_y",false),"Audio and accessibility coexist in persisted settings")
	game.feedback.set_volume("Master",old_master)
	var settings_path=run.settings_path
	run.settings_path="user://phase6-unavailable-test/subdir/settings.cfg"; run.save_preferences()
	check(not run.storage_note.is_empty() and run.invert_y,"Unavailable settings storage keeps session preferences active")
	run.settings_path=settings_path
	game.ui.outcome(false)
	check(game.ui.mode=="outcome" and not main.player.active,"Death interface pauses simulation")
	run.return_menu()
	check(not main.started and main.menu.visible and not main.player.active,"Return to main menu keeps mouse/player released")
	save.clear()
	if FileAccess.file_exists(run.settings_path): DirAccess.remove_absolute(ProjectSettings.globalize_path(run.settings_path))
	print("Phase 6: ",checks," checks; ",failures," failures")
	main.queue_free(); await create_timer(0.15).timeout
	quit(1 if failures else 0)
