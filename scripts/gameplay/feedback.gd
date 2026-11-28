extends Node
## Short original PCM cues. Later ambience/audio direction is a separate phase.
var voice: AudioStreamPlayer
func _ready() -> void:
	voice = AudioStreamPlayer.new()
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
