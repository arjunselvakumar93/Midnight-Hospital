extends "res://scripts/main.gd"
func make_session() -> Node:
	var chapter=preload("res://scripts/campaign/morgue_session.gd").new()
	chapter.main=self
	return chapter
func restart(resume_play: bool = true) -> void:
	player.position=hospital.get_node("PlayerSpawn").position
	player.rotation=Vector3.ZERO;player.camera.rotation=Vector3.ZERO;player.camera.position=Vector3(0,1.57,0);player.velocity=Vector3.ZERO
	player.crouched=false;player.shape.height=player.standing_height;player.collider.position.y=player.standing_height/2
	player.stamina=100;player.battery=100;player.flashlight_on=true;player.health=100;player.damage_recovery=0;player.foot_distance=0
	for door in get_tree().get_nodes_in_group("doors"):door.reset()
	if session:session.reset()
	if mvp:mvp.on_restart()
	if resume_play:resume()
	else:pause_game()
