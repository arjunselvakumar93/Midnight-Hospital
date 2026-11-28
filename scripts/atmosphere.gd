extends Node3D
## Slow isolated equipment fault. Comfort setting disables modulation.
@export var reduced_flashing := true
var elapsed := 0.0
func _process(delta: float) -> void:
	elapsed += delta
	var light := get_node_or_null("FaultyFluorescent") as OmniLight3D
	if light:
		var fault := maxf(0,1.0-absf(fmod(elapsed,19.0)-14.0))
		light.light_energy = 0.7 if reduced_flashing else 0.7-fault*0.5
