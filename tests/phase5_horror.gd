extends SceneTree
var checks := 0
var failures := 0
func check(value: bool, title: String) -> void:
	checks+=1
	if value: print("PASS: ",title)
	else: failures+=1; push_error("FAIL: "+title)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main); current_scene=main
	for i in range(5): await physics_frame
	var game=main.session
	var director=game.director
	check(director.EVENTS.size()==12,"Twelve registered horror events")
	check(game.feedback.voices.size()==12,"Bounded spatial voice pool")
	check(game.feedback.beds.size()==6,"Six positional ambience beds")
	for bus in game.feedback.BUSES:
		check(AudioServer.get_bus_index(bus)>=0,"Audio bus "+bus)
	var hearing=game.noise.last_event.duplicate(true)
	var locks=[]
	for door in get_nodes_in_group("doors"): locks.append(door.locked)
	for event in director.EVENTS:
		check(director.trigger(event.id,false),"Present original event "+event.id)
		director.visuals.reset()
	check(game.noise.last_event==hearing,"Scare audio never enters enemy hearing bus")
	var after=[]
	for door in get_nodes_in_group("doors"): after.append(door.locked)
	check(locks==after and game.flags.is_empty(),"Events preserve puzzle flags and physical locks")
	check(not director.trigger("corridor_flicker",false),"One-time event cannot repeat")
	check(not director.trigger("distant_door"),"Global scare cooldown enforced")
	director.reset(); director.rng.seed=719
	var first=[]
	for i in range(12): first.append(director.choose("corridor"))
	director.rng.seed=719
	var second=[]
	for i in range(12): second.append(director.choose("corridor"))
	check(first==second,"Weighted choices reproducible from seed")
	check(not director.eligible(director.EVENTS[10],"corridor"),"Emergency event requires restored power")
	director.reduced_intensity=true
	check(not director.eligible(director.EVENTS[4],"corridor"),"Reduced scare intensity suppresses major apparitions")
	director.reduced_intensity=false
	game.feedback.set_volume("Enemy",0)
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Enemy")),"Per-bus zero volume mutes")
	game.feedback.set_volume("Enemy",0.7)
	main.resume(); director.enabled=false
	director.tension=0.8
	var health=main.player.health
	for i in range(20): director._process(0.1)
	check(director.tension<0.8 and main.player.health==health,"Safe exploration tension decays without damage")
	main.pause_game(); var before=director.time; director._process(1)
	check(director.time==before,"Pause freezes scare clock")
	main.restart(false)
	check(director.triggered.is_empty() and director.event_count==0,"New run resets one-time events and statistics")
	check(game.enemy.model.wrists.size()==2 and game.enemy.model.knees.size()==2,"Detailed articulated hands and knees built")
	check(game.feedback.synth("vent",true).loop_mode==AudioStreamWAV.LOOP_FORWARD,"Ambience uses looped original PCM")
	print("Phase 5: ",checks," checks; ",failures," failures")
	main.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)
