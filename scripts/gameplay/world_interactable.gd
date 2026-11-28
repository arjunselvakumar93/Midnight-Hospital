extends StaticBody3D
## One visible reusable interaction body; session owns puzzle rules.
@export var kind := "pickup"
@export var item_id := ""
@export var display_name := ""
var game: Node
var taken := false
var opened := false
var closed_position := Vector3.ZERO
var animation: Tween
func prompt() -> String:
	if kind == "drawer" or kind == "cabinet":
		return "[E] %s %s" % [("Take contents of" if not taken and opened else ("Close" if opened else "Open")),display_name]
	var verbs := {"pickup":"Pick up", "document":"Read", "keypad":"Enter code on", "power":"Operate", "exit":"Authorize", "hide":"Hide in"}
	return "[E] %s %s" % [verbs.get(kind,"Use"),display_name]
func interact() -> String:
	if kind == "drawer" or kind == "cabinet":
		if opened and not taken and not item_id.is_empty():
			if game.collect(item_id):
				taken = true
				get_node("Contents").hide()
			return ""
		opened = not opened
		if animation and animation.is_valid():
			animation.kill()
		animation = create_tween()
		animation.tween_property($Moving,"position:z",0.33 if opened else 0.0,0.28)
		return ""
	if taken:
		return ""
	return game.perform(self)
func reset() -> void:
	if animation and animation.is_valid():
		animation.kill()
	taken = false
	opened = false
	show()
	if has_node("Moving"):
		$Moving.position.z = 0
		$Contents.show()
