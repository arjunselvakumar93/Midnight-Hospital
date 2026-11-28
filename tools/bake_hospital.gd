extends SceneTree
## Run from the project root: Godot --headless --path . --script tools/bake_hospital.gd
func _initialize() -> void:
	var builder = load("res://scripts/environment.gd").new()
	var hospital := Node3D.new()
	hospital.name = "HospitalFloor"
	builder.build(hospital)
	DirAccess.make_dir_recursive_absolute("res://materials")
	for key in builder.p.palette.cache:
		ResourceSaver.save(builder.p.palette.cache[key],"res://materials/"+key+".res",ResourceSaver.FLAG_CHANGE_PATH)
	builder.set_owners(hospital,hospital)
	var packed := PackedScene.new()
	var result := packed.pack(hospital)
	if result == OK:
		result = ResourceSaver.save(packed,"res://scenes/hospital.tscn")
	print("Hospital bake result: ",result)
	hospital.free()
	quit(result)
