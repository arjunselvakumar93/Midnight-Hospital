extends "res://scripts/horror/director.gd"
func events() -> Array:
	return [
		{"id":"final_roof_wind","zone":"corridor","weight":1.0,"cooldown":80.0,"major":false,"minimum":0.0,"maximum":.7,"once":true,"kind":"audio","text":"Cold air moves under the sealed surface door."},
		{"id":"final_returning_steps","zone":"containment","weight":.8,"cooldown":100.0,"major":false,"minimum":.15,"maximum":.8,"once":true,"kind":"audio","text":"Footsteps cross the lower landing behind you."},
		{"id":"final_window","zone":"surface","weight":.45,"cooldown":150.0,"major":true,"minimum":.5,"maximum":1.0,"once":true,"kind":"visual","text":"A figure stands in the dawn-lit window, facing the wrong way."}
	]
