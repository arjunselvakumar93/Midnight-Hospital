extends Node
signal emitted(at: Vector3, intensity: float, kind: String, source: Node)
var last_event: Dictionary = {}
func emit_noise(at: Vector3, intensity: float, kind: String, source: Node = null) -> void:
	last_event = {"position":at,"intensity":intensity,"kind":kind}
	emitted.emit(at,intensity,kind,source)
static func foot_intensity(crouched: bool, sprinting: bool) -> float:
	return 1.8 if crouched else (12.0 if sprinting else 5.5)
