extends Node
## Only one current gameplay scene. Inactive chapter paths are strings, not preloads.
const TITLES=['The Awakening','The Surgery','The Forgotten','Project Midnight','Before Sunrise']
const REVELATIONS=[
 'The exit leads inward. Surgical isolation is sealed. Your wristband reads 013; this evacuation route was built to return you to the experiment.',
 'The emergency stairs descend instead of reaching the street. Below them, refrigeration units still hold a night-shift intake for subject 013.',
 'The maintenance tunnel ends at a restricted elevator. Its destination is marked PROJECT MIDNIGHT / NEURAL OBSERVATION.',
 'The containment lift opens toward the surface. Dawn is visible through a cracked service exit; the research decision will follow you out.',
 'The service route reaches the hospital roof as the first light breaks.'
]
const Store=preload('res://scripts/campaign/campaign_store.gd')
var storage=Store.new()
var state: Dictionary={}
var mode := 'demo'
var loading := false
var pending := ''
var requested := ''
var game: Node
var loading_layer: CanvasLayer
var message: Label
func _ready() -> void:
 state=storage.load_state()
 loading_layer=CanvasLayer.new();loading_layer.layer=80;add_child(loading_layer)
 var shade=ColorRect.new();shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);shade.color=Color(0.015,0.025,0.025);loading_layer.add_child(shade)
 message=Label.new();message.set_anchors_and_offsets_preset(Control.PRESET_CENTER);message.position=Vector2(-280,-50);message.custom_minimum_size=Vector2(560,100);message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;shade.add_child(message)
 loading_layer.hide()
func available(id: int) -> bool:
 return id in range(1,6) and ResourceLoader.exists('res://scenes/chapters/chapter_'+str(id)+'.tscn')
func bind_game(node: Node) -> void:
 game=node
 if mode!='campaign':
  if int(game.get_meta('chapter_id',1))>1:
   game.mvp.saves.save_path='user://chapter-preview-'+str(game.get_meta('chapter_id'))+'.json';game.mvp.saves.storage_key='chapter-preview-'+str(game.get_meta('chapter_id'));game.mvp.interface.home()
  return
 var saves=game.mvp.saves
 saves.save_path='user://campaign-chapter-'+str(state.current)+'.json';saves.storage_key='campaign-chapter-'+str(state.current)
 saves.snapshot_captured.connect(record_snapshot)
 game.mvp.difficulty=state.difficulty
 if pending=='restore':saves.memory=state.checkpoints.get(str(state.current),{}).duplicate(true)
 game.mvp.interface.home()
func new_campaign(difficulty: String='Normal') -> void:
 if difficulty not in ['Story','Normal','Nightmare']:return
 state=storage.fresh(difficulty);mode='campaign';storage.save(state);load_chapter(1,'new')
func continue_campaign() -> void:
 var saved=storage.load_state()
 if saved.is_empty():
  if state.is_empty():return
 else:state=saved
 mode='campaign';load_chapter(int(state.current),'restore' if state.checkpoints.has(str(state.current)) else 'new')
func import_demo() -> bool:
 if not is_instance_valid(game) or mode!='demo' or int(game.get_meta('chapter_id',1))!=1:return false
 var snapshot=game.mvp.saves.read_checkpoint()
 if snapshot.is_empty():snapshot=game.mvp.saves.read_backup()
 if snapshot.is_empty() or not game.mvp.saves.validate(snapshot):return false
 state=storage.fresh(snapshot.difficulty);state.checkpoints['1']=snapshot.duplicate(true);state.health=snapshot.health;state.battery=snapshot.battery
 storage.save(state);mode='campaign';load_chapter(1,'restore');return true
func play_demo() -> void:
 mode='demo';pending='';request_scene('res://scenes/main.tscn')
func load_chapter(id: int, action: String='new') -> bool:
 if loading or state.is_empty() or id not in state.unlocked or not available(id):return false
 state.current=id;pending=action;request_scene('res://scenes/chapters/chapter_'+str(id)+'.tscn');return true
func request_scene(path: String) -> void:
 if loading:return
 if is_instance_valid(game):game.pause_game()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;loading=true;requested=path;loading_layer.show();message.text='MIDNIGHT HOSPITAL\nPreparing '+(TITLES[int(state.current)-1] if mode=='campaign' else 'Original Demo')+'...'
 if ResourceLoader.load_threaded_request(path)!=OK:loading=false;loading_layer.hide();return
func _process(_delta: float) -> void:
 if loading:
  var progress: Array=[]
  var status=ResourceLoader.load_threaded_get_status(requested,progress)
  if status==ResourceLoader.THREAD_LOAD_FAILED or status==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
   loading=false;loading_layer.hide();return
  if status==ResourceLoader.THREAD_LOAD_LOADED:
   var scene=ResourceLoader.load_threaded_get(requested) as PackedScene
   game=null
   if get_tree().change_scene_to_packed(scene)!=OK:pending=''
   loading=false;loading_layer.hide()
 elif not pending.is_empty() and is_instance_valid(game) and game.session.navigation.synchronized:
  var action=pending;pending=''
  if action=='restore':
   if not game.mvp.saves.restore():game.mvp.storage_note=game.mvp.saves.error;game.mvp.interface.home()
   else:game.mvp.autosave=true
  else:
   game.mvp.begin_new(state.difficulty,true)
   game.player.health=maxf(1,state.health);game.player.battery=state.battery
   for id in state.supplies:game.session.inventory.add(id,int(state.supplies[id]))
func record_snapshot(data: Dictionary) -> void:
 if mode!='campaign' or state.is_empty():return
 state.checkpoints[str(state.current)]=data.duplicate(true);state.health=data.health;state.battery=data.battery;state.difficulty=data.difficulty
 if not storage.save(state) and is_instance_valid(game):game.mvp.storage_note=storage.error
func complete_chapter() -> void:
 if mode!='campaign' or state.is_empty():return
 var id=str(state.current)
 state.completed[id]={'seconds':game.session.elapsed,'documents':game.session.inventory.documents_found(),'scares':game.session.director.event_count,'damage':game.mvp.stats.damage}
 for record in game.session.inventory.contents:
  if preload('res://scripts/gameplay/catalog.gd').is_document(record) and record not in state.evidence:state.evidence.append(record)
 state.health=game.player.health;state.battery=game.player.battery
 state.supplies={}
 for item in ['battery','medkit']:
  if game.session.inventory.count(item)>0:state.supplies[item]=game.session.inventory.count(item)
 if int(state.current)<5 and int(state.current)+1 not in state.unlocked:state.unlocked.append(int(state.current)+1)
 storage.save(state)
 if int(state.current)==5:
  var ending=game.session.resolve_ending(state.decisions.get('research',''),state.decisions.get('evacuation','leave'))
  if ending not in state.endings:state.endings.append(ending)
  storage.save(state)
  game.session.ui.clear('BEFORE SUNRISE / '+ending.to_upper(),'chapter_complete')
  game.session.ui.label({'Disclosure':'The complete record reaches the public relay. Sirens turn toward the hospital as dawn breaks.','Containment':'The service wing seals behind you. The experiment ends here, but no one outside will know why.','Quiet escape':'You leave without carrying the record. The hospital keeps its account of the night.','Unanswered truth':'You escape with fragments. The original truth remains buried in the hospital archive.'}.get(ending,''),20)
  game.session.ui.label('Records %d / Scares %d' % [game.session.inventory.documents_found(),game.session.director.event_count])
  game.session.ui.button('Campaign menu',func():game.mvp.return_menu())
  return
 game.session.ui.clear('CHAPTER COMPLETE / '+TITLES[int(state.current)-1],'chapter_complete')
 game.session.ui.label(REVELATIONS[int(id)-1],20)
 game.session.ui.label('Active time %02d:%02d / Records %d / Scares %d' % [int(game.session.elapsed)/60,int(game.session.elapsed)%60,game.session.inventory.documents_found(),game.session.director.event_count])
 var next=int(state.current)+1
 game.session.ui.button('Enter '+TITLES[next-1],func():load_chapter(next)) if next<=5 and available(next) else game.session.ui.label('The next department is not implemented in this checkpoint. Campaign progress is retained.')
 game.session.ui.button('Campaign menu',func():game.mvp.return_menu())
func menu(ui: Node) -> void:
 ui.clear('CAMPAIGN / FIVE CHAPTERS','campaign')
 ui.label('Psychological horror and pursuit. Original demo saves are retained separately.',16)
 ui.button('New Campaign',func():setup(ui))
 ui.button('Continue Campaign',continue_campaign,not state.is_empty())
 ui.button('Chapter Selection',func():selection(ui),not state.is_empty())
 ui.button('Import original Chapter 1 checkpoint',func():
  if not import_demo():game.mvp.storage_note='No valid original checkpoint to import.';ui.home(),mode=='demo' and game.mvp.saves.available())
 ui.button('Play Original Demo',play_demo)
 if not state.is_empty():ui.label('Chapter %d / %s / %s\nCompletion %d%% / Endings %d' % [int(state.current),TITLES[int(state.current)-1],state.difficulty,state.completed.size()*20,state.endings.size()],16)
 ui.button('Back',ui.home)
func setup(ui: Node) -> void:
 ui.clear('NEW CAMPAIGN / CONTENT NOTICE','campaign_setup');ui.label('Pursuit, disturbing imagery and optional lighting changes. Reduced flashing is enabled by default. Starting replaces only the campaign slot; the original demo is retained.',16)
 var choice=OptionButton.new()
 for title in ['Story','Normal','Nightmare']:choice.add_item(title)
 choice.selected=1;ui.column.add_child(choice)
 ui.button('Begin Campaign',func():new_campaign(choice.get_item_text(choice.selected)))
 ui.button('Back',func():menu(ui))
func selection(ui: Node) -> void:
 ui.clear('CHAPTER SELECTION','chapters')
 for i in range(1,6):
  var id=i
  ui.button(str(i)+' / '+TITLES[i-1]+(' / locked' if i not in state.unlocked else (' / in development' if not available(i) else '')),func():load_chapter(id,'restore' if state.checkpoints.has(str(id)) else 'new'),i in state.unlocked and available(i))
 ui.button('Back',func():menu(ui))
