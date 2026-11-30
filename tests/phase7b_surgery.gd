extends SceneTree
var checks:=0
var failures:=0
func check(ok: bool, text: String) -> void:
	checks+=1
	if ok:print('PASS: ',text)
	else:failures+=1;push_error('FAIL: '+text)
func _initialize() -> void:call_deferred('run')
func by_item(game: Node, id: String) -> Node:
	for item in game.session.objects:
		if item.item_id==id:return item
	return null
func wait_for_chapter(manager: Node, expected: String) -> bool:
	var deadline=Time.get_ticks_msec()+30000
	while Time.get_ticks_msec()<deadline:
		if not manager.loading and manager.pending.is_empty() and is_instance_valid(manager.game) and manager.game.name==expected and manager.game.session.navigation.synchronized:return true
		await process_frame
	return false
func run() -> void:
	var manager=get_root().get_node('Campaign')
	var store=load('res://scripts/campaign/campaign_store.gd').new()
	store.path='user://phase7b-test-campaign-'+str(OS.get_process_id())+'.json'
	var chapter_path='user://phase7b-test-chapter-'+str(OS.get_process_id())+'.json'
	manager.storage=store;manager.state=store.fresh('Story');manager.mode='campaign';manager.pending=''
	manager.state.unlocked=[1,2];store.save(manager.state)
	var prior=Node3D.new();prior.name='PrecedingScene';root.add_child(prior);current_scene=prior
	check(manager.load_chapter(2,'new'),'Unlocked surgery chapter accepts a load request')
	var loaded=await wait_for_chapter(manager,'Chapter2')
	check(loaded,'Chapter 2 loads independently and synchronizes its baked navigation')
	if not loaded or not is_instance_valid(manager.game):
		print('Phase 7B: ',checks,' checks; ',failures,' failures')
		quit(1);return
	var game=manager.game
	check(not is_instance_valid(prior),'Chapter transition frees the previous scene before loading gameplay')
	check(game.get_meta('chapter_id')==2 and game.session.document_total()==3,'Surgery scene identifies its chapter and separate evidence set')
	check(game.hospital.get_node_or_null('Furniture/Room0')!=null and game.hospital.get_node_or_null('Furniture/Room9')!=null,'Surgical department contains distinct rooms across its full layout')
	check(game.hospital.get_meta('ambience_beds').size()>=6 and game.hospital.get_meta('hiding_locker_poses').size()>=4,'Chapter ambience and hiding locations are chapter-specific')
	check(game.session.director.events().size()==4,'Surgery installs four chapter-specific horror events')
	var storage_door=game.session.get_door('Room6')
	check(storage_door.locked and not game.session.collect('surgical_card'),'Restricted badge remains gated until the preparation order is read')
	check(game.session.collect('surgery_order') and game.session.collect('surgical_card'),'Preparation order and sterile badge can be collected')
	storage_door.interact(game.player)
	check(not storage_door.locked and game.session.flags.get('storage_authorized',false) and not game.session.flags.has('security_open'),'Sterile badge releases storage without mutating Chapter 1 state')
	var vent=by_item(game,'vent');var pump=by_item(game,'pump');var circuit_a=by_item(game,'A');var circuit_b=by_item(game,'B');var circuit_c=by_item(game,'C')
	check(game.session.perform(pump).contains('Prime Theatre A'),'Theatre B cannot bypass the ventilation prerequisite')
	game.session.perform(vent)
	check(game.session.flags.get('vent',false),'Theatre A ventilation puzzle activates')
	game.session.perform(pump)
	check(game.session.flags.get('equipment',false) and game.session.enemy.state!='Dormant','Theatre B starts equipment and fairly introduces the Patient')
	check(game.session.perform(circuit_a).contains('schedule') and not game.session.flags.get('circuit_A',false),'Wrong circuit order gives a readable reset hint')
	game.session.perform(circuit_b);game.session.perform(circuit_a);game.session.perform(circuit_c)
	check(game.session.flags.get('power',false),'Documented B-A-C circuit sequence restores power')
	var stair=by_item(game,'stair')
	check(game.session.perform(stair).contains('key'),'Stairwell requires the restricted key')
	game.session.collect('sterile_key')
	check(game.session.perform(stair).contains('evidence'),'Stairwell also requires the research trial evidence')
	game.session.collect('surgery_trial')
	game.mvp.saves.save_path=chapter_path;game.mvp.saves.storage_key='phase7b-chapter';game.mvp.saves.memory.clear()
	var probe=game.mvp.saves.capture()
	if not game.mvp.saves.validate(probe):print('CHECKPOINT PROBE: ',JSON.stringify(probe))
	var checkpoint_ok=game.mvp.saves.write_checkpoint()
	check(checkpoint_ok,'Chapter-specific puzzle state writes to an isolated checkpoint: '+game.mvp.saves.error)
	var snapshot=game.mvp.saves.read_checkpoint()
	check(not snapshot.is_empty() and game.mvp.saves.validate(snapshot),'Chapter 2 checkpoint validates with its own flags and items')
	game.mvp.saves.memory.clear();game.player.health=42;game.session.inventory.consume('surgery_trial')
	var restored=game.mvp.saves.restore()
	check(restored and game.player.health==100 and game.session.inventory.count('surgery_trial')==1 and game.session.flags.get('power',false) and not game.session.get_door('Room6').locked,'Disk checkpoint restores health, evidence, puzzle state and restricted access')
	var bad=snapshot.duplicate(true)
	if not bad.is_empty():bad.flags.power=true;bad.flags.erase('circuit_C')
	check(not bad.is_empty() and not game.mvp.saves.validate(bad),'Corrupted chapter puzzle progression is rejected')
	game.session.perform(stair)
	check(game.session.flags.exit_authorized and not game.session.get_door('Emergencyexit').locked,'Evidence and key release the emergency stairwell')
	game.session.finish(true)
	check(manager.state.completed.has('2') and manager.state.unlocked.has(3),'Chapter completion records statistics and unlocks the next campaign chapter')
	check(game.session.ui.mode=='chapter_complete' and manager.state.completed['2'].documents==2,'Campaign escape continues instead of ending; statistics record collected documents')
	manager.mode='demo';manager.pending='';game.queue_free();manager.game=null;current_scene=null
	for path in [store.path,store.path+'.bak',store.path+'.tmp',chapter_path,chapter_path+'.bak',chapter_path+'.tmp']:
		if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	await create_timer(.2).timeout
	print('Phase 7B: ',checks,' checks; ',failures,' failures')
	quit(1 if failures else 0)
