extends "res://scripts/horror/director.gd"
func events() -> Array:
	return [
		{"id":"lab_feed_echo","zone":"observation","weight":1.1,"cooldown":80.0,"major":false,"minimum":0.0,"maximum":.65,"once":true,"kind":"audio","text":"The monitor repeats your last breath."},
		{"id":"lab_pod_tap","zone":"containment","weight":.7,"cooldown":105.0,"major":false,"minimum":.2,"maximum":.8,"once":true,"kind":"audio","text":"Three taps from inside the sealed pod."},
		{"id":"lab_subject","zone":"analysis","weight":.4,"cooldown":150.0,"major":true,"minimum":.5,"maximum":1.0,"once":true,"kind":"visual","text":"The observation screen shows you from the other side of the room."},
		{"id":"lab_power","zone":"corridor","weight":.5,"cooldown":130.0,"major":false,"minimum":.3,"maximum":.9,"once":true,"kind":"light","text":"The signal lamps settle into a rhythm that matches your pulse."}
	]
