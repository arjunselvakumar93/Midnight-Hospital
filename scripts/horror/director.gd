extends Node
## Time advances only during active play. Scares never feed the enemy noise bus.
signal event_started(id: String)
const EVENTS = [
	{"id":"corridor_flicker","zone":"corridor","weight":3,"once":true,"major":false},
	{"id":"distant_door","zone":"any","weight":2,"once":false,"major":false},
	{"id":"empty_footsteps","zone":"patient","weight":2,"once":false,"major":false},
	{"id":"broken_announcement","zone":"reception","weight":2,"once":true,"major":false},
	{"id":"doorway_silhouette","zone":"corridor","weight":1,"once":true,"major":true},
	{"id":"room_light_out","zone":"patient","weight":2,"once":true,"major":false},
	{"id":"monitor_awakes","zone":"nurse","weight":3,"once":true,"major":false},
	{"id":"wheelchair_roll","zone":"corridor","weight":2,"once":true,"major":false},
	{"id":"locked_knocking","zone":"security","weight":2,"once":false,"major":false},
	{"id":"help_whisper","zone":"utility","weight":2,"once":true,"major":false},
	{"id":"emergency_dip","zone":"any","weight":1,"once":true,"major":true,"flag":"power"},
	{"id":"report_echo","zone":"patient","weight":3,"once":true,"major":true,"flag":"enemy_introduced"}]
var game: Node
var rng := RandomNumberGenerator.new()
var tension := 0.0
var darkness := 0.0
var since_event := 30.0
var major_cooldown := 0.0
var time := 0.0
var tick := 0.0
var triggered: Dictionary = {}
var visits: Dictionary = {}
var cooldowns: Dictionary = {}
var event_count := 0
var enabled := true
var reduced_intensity := false
var visuals: Node3D
var subtitle := ""
var subtitle_time := 0.0

func _ready() -> void:
	rng.randomize()
	visuals = make_visuals()
	visuals.game = game
	add_child(visuals)

func zone_at(at: Vector3) -> String:
	if at.z>3: return "reception"
	if absf(at.x)<2.5: return "corridor"
	if at.x<0 and at.z>-4: return "security"
	if at.x>0 and at.z>-14: return "utility" if at.z<-4 else "nurse"
	return "patient"

func eligible(event: Dictionary, zone: String) -> bool:
	if event.once and triggered.has(event.id): return false
	if float(cooldowns.get(event.id,0))>time: return false
	if event.zone!="any" and event.zone!=zone: return false
	if event.has("flag") and not game.flags.get(event.flag,false): return false
	if event.major and (major_cooldown>0 or reduced_intensity or game.enemy.state in ["Chase","Attack"]): return false
	if event.major and game.enemy.state!="Dormant" and game.enemy.position.distance_to(game.main.player.position)<7: return false
	return true

func choose(zone: String) -> String:
	var choices: Array[Dictionary] = []
	var total := 0.0
	for event in events():
		if eligible(event,zone):
			choices.append(event)
			total += event.weight
	if choices.is_empty(): return ""
	var value := rng.randf()*total
	for event in choices:
		value -= event.weight
		if value<=0: return event.id
	return choices.back().id

func trigger(id: String, enforce: bool = true) -> bool:
	var event: Dictionary = {}
	for candidate in events():
		if candidate.id==id: event=candidate
	if event.is_empty(): return false
	if enforce and (since_event<22 or not eligible(event,zone_at(game.main.player.position))): return false
	if event.once and triggered.has(id): return false
	triggered[id] = true
	cooldowns[id] = time+95
	since_event = 0
	if event.major: major_cooldown=75
	event_count += 1
	var at: Vector3 = game.main.player.global_position
	var kind := "creak"
	var presentation: String=event.get("presentation",id)
	match presentation:
		"corridor_flicker","room_light_out","emergency_dip": kind="flicker"
		"distant_door": kind="close"; at=Vector3(-6,1,-19)
		"empty_footsteps": kind="recorded_steps"; at=Vector3(0,0,-8)
		"broken_announcement": kind="announcement"; at=Vector3(0,2.7,6)
		"monitor_awakes": kind="monitor"; at=Vector3(6,1,0)
		"locked_knocking": kind="knock"; at=Vector3(-3,1,0)
		"help_whisper": kind="whisper"; at=Vector3(6,1.4,-10)
		"report_echo": kind="announcement"; at=Vector3(5,1.5,-20)
	game.feedback.play_at(kind,at,"Dialogue" if kind in ["whisper","announcement"] else "Ambience",-30 if reduced_intensity else -25)
	subtitle = {"broken_announcement":"[PA, distorted] Visitors: remain in reception.","help_whisper":"[Distant, breath-like whisper] Helpâ€¦","report_echo":"[Recorded announcement] Patient 013: observation continues.","locked_knocking":"[Three knocks behind a closed door]","empty_footsteps":"[An old recording of footsteps, somewhere beyond the ward]"}.get(id,"[Hospital: "+id.replace("_"," ")+"]")
	if event.has("caption"): subtitle=event.caption
	subtitle_time = 5
	visuals.present(presentation)
	event_started.emit(id)
	return true

func _process(delta: float) -> void:
	if not game.main.player.active or game.ended: return
	time += delta
	since_event += delta
	major_cooldown = maxf(0,major_cooldown-delta)
	subtitle_time = maxf(0,subtitle_time-delta)
	var player = game.main.player
	var dark: bool = game.visibility_at(player.position)<0.35 and (not player.flashlight_on or player.battery<=0)
	darkness = clampf(darkness+(delta if dark else -delta*2),0,35)
	var danger := 0.0
	if game.enemy.state!="Dormant":
		danger=clampf(1.0-player.position.distance_to(game.enemy.position)/18,0,1)*0.5
		if game.enemy.state in ["Chase","Attack"]: danger+=0.4
	var target := clampf(danger+(1.0-player.health/100)*0.25+darkness/120+minf(0.15,game.inventory.documents_found()*0.02),0,1)
	tension = move_toward(tension,target,delta*(0.16 if target>tension else 0.045))
	tick -= delta
	if tick>0: return
	tick = 2
	var zone := zone_at(player.position)
	visits[zone] = float(visits.get(zone,0))+2
	if enabled and since_event>lerpf(65,35,tension) and player.velocity.length()>0.15 and game.enemy.state not in ["Chase","Attack"]:
		# Let a new location breathe before using an atmospheric event.
		if visits[zone]>4:
			var id := choose(zone)
			if not id.is_empty(): trigger(id)

func reset() -> void:
	triggered.clear()
	visits.clear()
	cooldowns.clear()
	tension=0
	darkness=0
	time=0
	since_event=30
	major_cooldown=0
	event_count=0
	subtitle_time=0
	visuals.reset()


func events() -> Array:
	return EVENTS
func make_visuals() -> Node3D:
	return preload("res://scripts/horror/atmosphere.gd").new()
