extends SceneTree

func _initialize() -> void:
	var store = load("res://scripts/campaign/campaign_store.gd").new()
	var state: Dictionary = store.fresh("Normal")
	state.current = 2
	state.unlocked = [1, 2]
	state.completed["1"] = {"seconds": 31.2, "documents": 2, "scares": 1, "damage": 12.0}
	state.checkpoints["1"] = {"version": 1, "difficulty": "Normal"}
	state.evidence = ["incident", "admission"]
	state.health = 83.0
	state.battery = 65.0
	state.supplies = {"battery": 1}
	var directory := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/fixtures"))
	if directory != OK:
		push_error("Unable to create fixture directory")
		quit(1)
		return
	var file := FileAccess.open("res://tests/fixtures/v1.0.0_campaign_save.json", FileAccess.WRITE)
	if file == null:
		push_error("Unable to write the v1.0.0 campaign fixture")
		quit(1)
		return
	file.store_string(store.encode(state))
	file.close()
	print("Wrote deterministic v1.0.0 campaign fixture using the tagged campaign_store serializer")
	quit(0)
