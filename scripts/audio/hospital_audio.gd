extends Node
## Original deterministic PCM synthesis. Presentation never emits AI hearing events.
const BUSES = ["Master", "Music", "Ambience", "Sound effects", "Enemy", "Dialogue"]
var game: Node
var cache: Dictionary = {}
var voices: Array[AudioStreamPlayer3D] = []
var beds: Array[AudioStreamPlayer3D] = []
var voice: AudioStreamPlayer
var elapsed := 0.0
var pulse := 0.0
var enemy_breath := 0.0
var occlusion_clock := 0.0
var occlusion_cursor := 0
var variation := 0
var volumes: Dictionary = {}
var previous_health := 100.0
var previous_light := true
var last_enemy_state := "Dormant"
var music: AudioStreamPlayer
var vocal_time := 16.0

func _ready() -> void:
	for bus in BUSES:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
			AudioServer.set_bus_send(AudioServer.bus_count-1,"Master")
		volumes[bus] = 0.8 if bus == "Master" else 0.7
		set_volume(bus,volumes[bus])
	load_mixer_preferences()
	voice = AudioStreamPlayer.new()
	voice.bus = "Sound effects"
	voice.volume_db = -23
	if OS.has_feature("web"):
		voice.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(voice)
	music=AudioStreamPlayer.new()
	music.bus="Music"; music.stream=synth("drone",true); music.volume_db=-60
	if OS.has_feature("web"): music.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
	add_child(music)
	for i in range(12):
		var player := AudioStreamPlayer3D.new()
		player.max_distance = 22
		player.unit_size = 2.0
		player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		if OS.has_feature("web"):
			player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		add_child(player)
		voices.append(player)
	for data in game.main.hospital.get_meta("ambience_beds",[[Vector3(0,2,7),"vent"],[Vector3(0,2,-9),"buzz"],[Vector3(-6,1,-10),"drip"],[Vector3(6,1,0),"monitor"],[Vector3(-6,1,0),"machinery"],[Vector3(6,1,-10),"vent"]]):
		var bed := AudioStreamPlayer3D.new()
		bed.position = data[0]
		bed.stream = synth(data[1],true)
		bed.bus = "Ambience"
		bed.max_distance = 13
		bed.volume_db = -55
		bed.set_meta("gain",-37.0)
		if OS.has_feature("web"):
			bed.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		add_child(bed)
		beds.append(bed)

func set_volume(bus: String, amount: float) -> void:
	if not BUSES.has(bus) or not is_finite(amount):
		return
	volumes[bus] = clampf(amount,0,1)
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index,amount<=0)
	AudioServer.set_bus_volume_db(index,linear_to_db(maxf(amount,0.0001)))

func synth(kind: String, looped: bool = false) -> AudioStreamWAV:
	var key := kind+str(looped)
	if cache.has(key):
		return cache[key]
	var stream := AudioStreamWAV.new()
	stream.mix_rate = 16000
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var seconds := 1.5 if kind in ["whisper","announcement","breath","vent","machinery","alarm","drone","patient_voice"] else 0.32
	if kind=="knock": seconds=0.36
	var count := int(seconds*16000)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var random := RandomNumberGenerator.new()
	random.seed = abs(kind.hash())+731
	var filtered := 0.0
	for i in range(count):
		var t := float(i)/16000
		var noise := random.randf_range(-1,1)
		filtered = lerpf(filtered,noise,0.08)
		var wave := 0.0
		match kind:
			"drone": wave=sin(TAU*55*t)*0.12+sin(TAU*58*t)*0.05+sin(TAU*82.5*t)*0.035
			"vent": wave = filtered*0.8+sin(TAU*54*t)*0.08
			"buzz","flicker": wave = sin(TAU*100*t)*0.18+sin(TAU*201*t)*0.06+noise*0.025
			"machinery","creak","hinge": wave = sin(TAU*(67+sin(t*9)*9)*t)*0.18+filtered*0.4
			"drip": wave = sin(TAU*(1100-650*t)*t)*exp(-t*22)*0.7
			"monitor","keypad","switch": wave = sin(TAU*880*t)*0.3*(1.0 if t<0.075 else 0.0)
			"whisper","announcement": wave = (filtered*1.2+noise*0.1)*(0.5+sin(t*11)*0.3)*(0.6+sin(t*37)*0.2)
			"recorded_steps": wave = sin(TAU*230*t)*exp(-t*18)*0.3+noise*0.03
			"patient_voice": wave=filtered*(0.4+sin(t*7)*0.2)+sin(TAU*75*t)*filtered*0.8
			"breath": wave = filtered*(0.35+sin(t*4.1)*0.25)
			"alarm": wave = sin(TAU*(330+sin(t*5)*55)*t)*0.22
			"heartbeat": wave = sin(TAU*55*t)*exp(-t*23)*0.7+sin(TAU*69*t)*exp(-absf(t-0.14)*40)*0.25
			"heal": wave = sin(TAU*(400+220*t)*t)*0.2+filtered*0.2
			"collect","inventory": wave = sin(TAU*660*t)*exp(-t*20)*0.3
			"knock": wave=(filtered*1.8+sin(TAU*120*t)*0.35)*exp(-fmod(t,0.12)*60)
			"close","attack","fuse": wave = filtered*exp(-t*26)*2+sin(TAU*94*t)*exp(-t*20)*0.4
			_: wave = (noise*0.35+sin(TAU*130*t)*0.15)*exp(-t*24)
		var envelope := minf(1,t*80)*minf(1,(seconds-t)*40)
		bytes.encode_s16(i*2,int(clampf(wave*envelope,-0.9,0.9)*32767))
	stream.data = bytes
	if looped:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	cache[key] = stream
	return stream

func play_at(kind: String, at: Vector3, bus: String = "Sound effects", gain: float = -25) -> AudioStreamPlayer3D:
	for player in voices:
		if not player.playing:
			player.global_position = at
			player.bus = bus
			var variant_kind := kind
			if kind=="footstep": variant_kind=("patient_step_" if bus=="Enemy" else "step_")+str(variation%3)
			player.stream = synth(variant_kind)
			player.volume_db = gain
			player.pitch_scale = (0.72 if kind=="footstep" and bus=="Enemy" else 0.95)+float(variation%5)*0.025
			variation += 1
			player.set_meta("gain",gain)
			player.set_meta("blocked",false)
			if DisplayServer.get_name()!="headless": player.play()
			return player
	return null # Bounded overlap; presentation may be dropped, never gameplay input.

func cue(success: bool = true) -> void:
	voice.bus="Sound effects"
	voice.stream = synth("collect" if success else "close")
	if DisplayServer.get_name()!="headless": voice.play()

func interface_cue(kind: String = "inventory", bus: String = "Sound effects") -> void:
	voice.bus=bus
	voice.stream=synth(kind)
	if DisplayServer.get_name()!="headless": voice.play()

func world_cue(at: Vector3, frequency: float = 120, _seconds: float = 0.07) -> void:
	play_at("footstep" if frequency>=110 else "attack",at,"Enemy" if frequency<130 else "Sound effects")

func connect_world(noise: Node) -> void:
	noise.emitted.connect(func(at: Vector3, _intensity: float, kind: String, source: Node):
		if kind == "door":
			play_at("hinge",at,"Enemy" if source == game.enemy else "Sound effects")
		elif kind == "electrical switch":
			play_at("fuse" if not game.flags.get("fuse_inserted",false) else "switch",at))

func _process(delta: float) -> void:
	# Native headless validation has no audio device; Web headless browsers still use Web Audio.
	if DisplayServer.get_name()=="headless": return
	if not game or not is_instance_valid(game.main.player):
		return
	var player = game.main.player
	var active: bool = player.active and not game.ended
	var intro: bool = game.main.mvp and game.main.mvp.intro_active
	var presenting: bool = active or intro
	var menu_open: bool = game.main.menu.visible
	var ambience_active: bool = presenting or menu_open
	voice.stream_paused = not presenting and not menu_open and game.ui.mode.is_empty()
	for sound in voices:
		sound.stream_paused = not presenting
		var target: float=float(sound.get_meta("gain",-25.0))-(10.0 if sound.get_meta("blocked",false) else 0.0)
		sound.volume_db=move_toward(sound.volume_db,target,delta*30)
	for bed in beds:
		var audible: bool=bed.global_position.distance_squared_to(player.global_position)<pow(bed.max_distance+1.0,2)
		bed.stream_paused = not ambience_active or not audible
		if ambience_active and audible and not bed.playing:
			bed.play()
		var target_gain := float(bed.get_meta("gain"))-(10.0 if bed.get_meta("blocked",false) else 0.0)-(8.0 if intro or menu_open else 0.0) if ambience_active else -65.0
		bed.volume_db = move_toward(bed.volume_db,target_gain,delta*14)
	music.stream_paused=not active
	if not active:
		return
	elapsed += delta
	pulse -= delta
	enemy_breath -= delta
	occlusion_clock -= delta
	var tension: float = game.director.tension if game.get("director") else 0.0
	music.stream_paused=not active
	if not music.playing: music.play()
	music.volume_db=move_toward(music.volume_db,lerpf(-60,-37,tension),delta*5)
	vocal_time-=delta
	if vocal_time<=0 and game.enemy.state in ["Patrol","Search","Return"]:
		play_at("patient_voice",game.enemy.global_position+Vector3.UP*1.5,"Enemy",-35)
		vocal_time=16+sin(elapsed)*3
	if pulse<=0:
		if tension>0.45 or player.health<35:
			play_at("heartbeat",player.global_position,"Music",lerpf(-36,-24,tension))
		if player.stamina<60 or player.health<35:
			play_at("breath",player.global_position,"Sound effects",-32 if player.health>=35 else -26)
		pulse = lerpf(2.2,0.85,tension)
	if game.enemy and game.enemy.state!="Dormant" and enemy_breath<=0:
		play_at("breath",game.enemy.global_position+Vector3.UP*1.6,"Enemy",-24 if game.enemy.state=="Chase" else -31)
		if game.enemy.state in ["Search","Investigate"] and last_enemy_state!=game.enemy.state:
			play_at("creak",game.enemy.global_position,"Enemy",-30)
		last_enemy_state = game.enemy.state
		enemy_breath = 4.1+sin(elapsed)*0.8
	if previous_light!=player.flashlight_on:
		play_at("switch",player.global_position)
	if previous_health<player.health:
		play_at("heal",player.global_position)
	previous_light = player.flashlight_on
	previous_health = player.health
	if occlusion_clock<=0:
		occlusion_clock = 0.1
		var sources: Array=voices+beds
		# Spread work across frames; one round still completes within half a second.
		for _sample in range(4):
			var sound: AudioStreamPlayer3D=sources[occlusion_cursor%sources.size()]
			occlusion_cursor+=1
			if not sound.playing or sound.stream_paused or sound.global_position.distance_squared_to(player.global_position)>pow(sound.max_distance,2):
				continue
			var query := PhysicsRayQueryParameters3D.create(player.global_position+Vector3.UP*1.5,sound.global_position,1)
			var blocked: bool = not player.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
			sound.set_meta("blocked",blocked)

func reset_audio() -> void:
	voice.stop()
	for sound in voices: sound.stop()
	music.volume_db=-60
	previous_health=100
	previous_light=true

func _exit_tree() -> void:
	for sound in voices+beds:
		sound.stream_paused=false; sound.stop(); sound.stream=null
	if is_instance_valid(music): music.stream_paused=false; music.stop(); music.stream=null
	if is_instance_valid(voice): voice.stream_paused=false; voice.stop(); voice.stream=null
	cache.clear()

func load_mixer_preferences(path: String = "user://settings.cfg") -> void:
	var settings := ConfigFile.new()
	if preload("res://scripts/platform/persistent_store.gd").load_config(settings,path)==OK:
		for bus in BUSES:
			var gain: Variant=settings.get_value("audio",bus,volumes[bus])
			if typeof(gain) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(gain)): set_volume(bus,float(gain))
