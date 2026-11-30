extends "res://scripts/main.gd"
func make_session() -> Node:
	var chapter=preload("res://scripts/campaign/final_session.gd").new();chapter.main=self;return chapter
func restart(resume_play:bool=true) -> void:
	player.position=hospital.get_node("PlayerSpawn").position;player.rotation=Vector3.ZERO;player.camera.rotation=Vector3.ZERO;player.velocity=Vector3.ZERO
	player.stamina=100;player.battery=100;player.health=100;player.crouched=false;player.shape.height=player.standing_height;player.collider.position.y=player.standing_height/2
	for door in get_tree().get_nodes_in_group("doors"):door.reset()
	if session:session.reset()
	if mvp:mvp.on_restart()
	if resume_play:resume()
	else:pause_game()
