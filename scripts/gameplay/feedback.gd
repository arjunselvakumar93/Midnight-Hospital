extends Node
## Short original PCM cues. Later ambience/audio direction is a separate phase.
var voice: AudioStreamPlayer
func _ready() -> void:
	voice = AudioStreamPlayer.new()
	if OS.has_feature("web"):
		voice.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	voice.volume_db = -21
	add_child(voice)
func cue(success: bool = true) -> void:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var bytes := PackedByteArray()
	var length := 3308
	bytes.resize(length*2)
	for i in range(length):
		var envelope := sin(PI*float(i)/length)*0.4
		var value := int(sin(TAU*(660.0 if success else 150.0)*i/22050)*envelope*32767)
		bytes.encode_s16(i*2,value)
	stream.data = bytes
	voice.stream = stream
	voice.play()

func world_cue(at: Vector3, frequency: float = 120, seconds: float = 0.07) -> void:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var frames := int(seconds*22050)
	var data := PackedByteArray()
	data.resize(frames*2)
	for i in range(frames):
		var envelope := sin(PI*float(i)/frames)*exp(-float(i)/maxf(1,frames)*4)
		data.encode_s16(i*2,int(sin(TAU*frequency*i/22050)*envelope*16000))
	stream.data = data
	var sound := AudioStreamPlayer3D.new()
	if OS.has_feature("web"):
		sound.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(sound)
	sound.global_position = at+Vector3.UP*0.2
	sound.stream = stream
	sound.volume_db = -16
	sound.max_distance = 18
	sound.finished.connect(sound.queue_free)
	sound.play()
