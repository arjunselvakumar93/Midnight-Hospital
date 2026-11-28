extends Node3D
var manager: Node
var interior := Vector3(0,0.05,0)
var approach := Vector3(0,0.05,1.15)
var eye_height := 1.55
var view_yaw := PI
var label := "locker"
func prompt() -> String:
	return "[E] Hide in "+label
func interact() -> String:
	return manager.toggle(self)
func approach_position() -> Vector3:
	return global_transform * approach
