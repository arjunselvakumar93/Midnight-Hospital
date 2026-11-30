extends "res://scripts/horror/director.gd"
func events() -> Array:
	return [
		{"id":"morgue_drawer","presentation":"locked_knocking","caption":"[A refrigerated drawer rolls open somewhere behind you.]","zone":"any","once":true,"weight":3,"major":false},
		{"id":"morgue_steps","presentation":"empty_footsteps","caption":"[Slow steps cross the service corridor, then stop.]","zone":"corridor","once":true,"weight":2,"major":false},
		{"id":"morgue_inspection","presentation":"room_light_out","caption":"[The inspection lamp dims. The hallway remains visible.]","zone":"patient","once":true,"weight":2,"major":false},
		{"id":"generator_voice","presentation":"help_whisper","caption":"[A voice vibrates through the generator casing.]","zone":"any","once":true,"weight":1,"major":true,"flag":"generator_power"}]
func make_visuals() -> Node3D:
	return preload("res://scripts/campaign/morgue_atmosphere.gd").new()
