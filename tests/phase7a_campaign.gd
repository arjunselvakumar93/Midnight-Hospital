extends SceneTree
var checks:=0
var failures:=0
func check(ok: bool, text: String) -> void:
 checks+=1
 if ok:print('PASS: ',text)
 else:failures+=1;push_error('FAIL: '+text)
func _initialize() -> void:call_deferred('run')
func run() -> void:
 var store=load('res://scripts/campaign/campaign_store.gd').new()
 store.path='user://phase7-test-campaign-'+str(OS.get_process_id())+'.json'
 var demo_path='user://phase7-test-demo-'+str(OS.get_process_id())+'.json'
 var data=store.fresh('Story')
 check(store.valid(data),'Fresh campaign validates')
 check(data.unlocked==[1] and data.current==1,'Only first chapter initially unlocked')
 check(data.difficulty=='Story','Campaign difficulty recorded')
 check(store.valid(store.decode(store.encode(data))) and store.decode(store.encode(data)).difficulty==data.difficulty and store.decode(store.encode(data)).current==data.current,'Checksummed campaign roundtrip')
 check(store.decode('{broken').is_empty(),'Malformed campaign JSON rejected')
 var bad=data.duplicate(true);bad.version=900
 var versions_rejected=not store.valid(bad)
 bad.version='2';versions_rejected=versions_rejected and not store.valid(bad)
 bad.version=false;versions_rejected=versions_rejected and not store.valid(bad)
 check(versions_rejected,'Future and incorrectly typed campaign versions rejected')
 bad=data.duplicate(true);bad.unlocked=[1,3]
 check(not store.valid(bad),'Skipped chapter unlock rejected')
 bad=data.duplicate(true);bad.current=5
 check(not store.valid(bad),'Locked current chapter rejected')
 bad=data.duplicate(true);bad.health=INF
 check(not store.valid(bad),'Nonfinite campaign resources rejected')
 bad=data.duplicate(true);bad.supplies={'access_card':1}
 check(not store.valid(bad),'Obsolete quest items cannot enter campaign supplies')
 check(store.save(data),'Campaign writes a verified native record')
 data.health=71;check(store.save(data),'Campaign update retains backup')
 var f=FileAccess.open(store.path,FileAccess.WRITE);f.store_string('broken');f.close()
 check(store.load_state().health==100,'Damaged primary recovers prior valid campaign')
 var manager=get_root().get_node_or_null('Campaign')
 if not manager:
  manager=load('res://scripts/campaign/chapter_manager.gd').new();manager.name='Campaign';root.add_child(manager)
 manager.storage=store;manager.state=store.fresh();manager.mode='demo'
 var main=load('res://scenes/main.tscn').instantiate();root.add_child(main);current_scene=main
 for i in range(8):await physics_frame
 var ready_until=Time.get_ticks_msec()+10000
 while not main.session.navigation.synchronized and Time.get_ticks_msec()<ready_until:await physics_frame
 main.mvp.saves.save_path=demo_path
 main.mvp.saves.storage_key='phase7-test-demo'
 main.resume()
 check(main.mvp.saves.write_checkpoint(),'Original demo checkpoint is independently writable')
 var original=FileAccess.get_file_as_string(main.mvp.saves.save_path)
 check(manager.available(1) and not manager.available(0),'Chapter registry validates availability')
 check(not manager.load_chapter(5),'Locked chapter load cannot mutate scene')
 check(manager.import_demo(),'Explicit migration accepts a valid v1 snapshot')
 var deadline=Time.get_ticks_msec()+20000
 while (manager.loading or manager.pending!='' or not is_instance_valid(manager.game)) and Time.get_ticks_msec()<deadline:await process_frame
 check(manager.mode=='campaign' and manager.state.checkpoints.has('1'),'Migration retains campaign checkpoint')
 check(FileAccess.get_file_as_string(demo_path)==original,'Legacy demo bytes survive migration and load')
 check(is_instance_valid(current_scene) and current_scene.name=='Chapter1','Chapter 1 scene independently loaded')
 check(not is_instance_valid(main),'Previous scene and its player are freed')
 var chapter=manager.game
 check(chapter.mvp.saves.storage_key=='campaign-chapter-1','Campaign uses a separate web/native checkpoint slot')
 check(chapter.player.active and chapter.player.health==100,'Migrated checkpoint resumes gameplay')
 chapter.session.finish(true)
 check(manager.state.unlocked==[1,2] and manager.state.completed.has('1'),'Campaign exit records statistics and unlocks next chapter')
 check(chapter.session.ui.mode=='chapter_complete','Campaign exit differs from standalone escape')
 manager.play_demo()
 deadline=Time.get_ticks_msec()+20000
 while (manager.loading or not is_instance_valid(manager.game)) and Time.get_ticks_msec()<deadline:await process_frame
 check(manager.mode=='demo' and manager.game.mvp.saves.storage_key=='checkpoint','Standalone mode returns to its original slot')
 manager.game.session.finish(true)
 check(manager.game.session.ui.mode=='outcome','Standalone retains original escape ending')
 manager.game.queue_free();manager.game=null;manager.mode='demo';manager.state={}
 for path in [store.path,store.path+'.bak',store.path+'.tmp',demo_path,demo_path+'.bak']:
  if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
 await create_timer(.2).timeout
 print('Phase 7A: ',checks,' checks; ',failures,' failures')
 quit(1 if failures else 0)
