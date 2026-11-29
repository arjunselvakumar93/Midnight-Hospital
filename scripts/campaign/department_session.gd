extends 'res://scripts/gameplay/session.gd'
const EXTRA=preload('res://scripts/campaign/chapter_catalog.gd')
func _ready() -> void:
 super._ready()
 enemy.position=Vector3(0,.05,-35);enemy.last_known=enemy.position;enemy.target=enemy.position
 enemy.patrol_points.assign([Vector3(0,0,-35),Vector3(0,0,-26),Vector3(0,0,-17),Vector3(0,0,-8),Vector3(0,0,1),Vector3(-5.5,0,-9),Vector3(5.5,0,-9)])
func make_navigation() -> NavigationRegion3D:
 var nav=super.make_navigation();nav.cache_path='res://resources/chapter_2_navigation.res';nav.prefer_cache=true;return nav
func make_director() -> Node:
 return preload('res://scripts/campaign/department_director.gd').new()
func build_world() -> void:
 add_object('surgery_order','document',Vector3(5.5,1,1))
 add_object('surgical_card','cabinet',Vector3(-5.5,.7,1),'Sterile badge cabinet')
 add_object('surgery_circuit','document',Vector3(5.5,1,-26))
 add_object('surgery_trial','document',Vector3(5.5,1,-8))
 add_object('sterile_key','pickup',Vector3(-5.5,1,-26))
 add_object('battery','pickup',Vector3(5.5,1,-18))
 add_object('medkit','pickup',Vector3(-5.5,1,-18))
 for entry in [['vent',Vector3(-5.5,1.3,-8),'Theatre A ventilation'],['pump',Vector3(5.5,1.3,-10),'Theatre B perfusion'],['B',Vector3(4,1.3,-28),'Circuit B'],['A',Vector3(5,1.3,-28),'Circuit A'],['C',Vector3(6,1.3,-28),'Circuit C'],['stair',Vector3(-5.5,1.3,-37),'Stairwell isolation release']]:add_object(entry[0],'chapter',entry[1],entry[2])
 var panel=add_object('circuit','chapter',Vector3(7,1.3,-28),'Electrical isolation schedule');panel.name='PowerPanel'
 var indicator=p.box(panel,'FuseIndicator',Vector3(0,0,.15),Vector3(.1,.1,.05),'glow',false);indicator.hide()
func configure_doors() -> void:
 for door in get_tree().get_nodes_in_group('doors'):
  door.game=self;door.required_key='';door.required_flag=''
  door.locked=door.name=='Mainentrance' or (door.name=='Room6' and not flags.get('storage_authorized',false)) or (door.name=='Emergencyexit' and not flags.get('exit_authorized',false))
  door.lock_reason='Sterile badge required; read the preparation order.' if door.name=='Room6' else 'Release the stairwell isolation controller.'
  if door.name=='Room6':door.required_flag='storage_authorized'
func collect(id: String) -> bool:
 if id=='surgical_card' and inventory.count('surgery_order')==0:notify('Read the preparation order in the prep room before handling a sterile badge.');return false
 var collected=super.collect(id)
 if collected and id=='surgical_card':flags.storage_authorized=true
 return collected
func perform(item: Node) -> String:
 if item.kind!='chapter':return super.perform(item)
 var id: String=item.item_id
 if id=='vent':
  if inventory.count('surgical_card')==0:return 'Sterile access badge required.'
  flags.vent=true;notify('Ventilation primed. Continue to Theatre B.')
 elif id=='pump':
  if not flags.get('vent',false):return 'Prime Theatre A ventilation before starting perfusion.'
  flags.equipment=true;enemy.activate();enemy.grace=6;notify('Theatre systems online. Restore the electrical circuit.')
 elif id in ['B','A','C']:
  if not flags.get('equipment',false):return 'Restore theatre equipment before closing the emergency circuit.'
  var order=['B','A','C'];var next=0
  for part in order:
   if flags.get('circuit_'+part,false):next+=1
  if next>=3:return 'Emergency bus stable.'
  if id!=order[next]:
   for part in order:flags['circuit_'+part]=false
   flags.power=false;return 'Relay tripped. The schedule gives the order: restart at B.'
  flags['circuit_'+id]=true
  flags.power=id=='C';notify('Circuit '+id+' seated.' if not flags.power else 'Emergency power restored.')
 elif id=='stair':
  if not flags.get('power',false):return 'Restore the B-A-C emergency circuit first.'
  if inventory.count('sterile_key')==0:return 'Isolation key required from restricted storage.'
  if inventory.count('surgery_trial')==0:return 'Recover the transfer trial evidence from Theatre B before leaving.'
  flags.exit_authorized=true;get_door('Emergencyexit').set_locked(false);notify('Stairwell released. Cross the north exit.')
 else:return 'Isolation order: B, then A, then C. Read the electrical schedule.'
 noise.emit_noise(item.global_position,10,'machinery',main.player);feedback.play_at('switch',item.global_position);apply_power()
 return ''
func _process(delta: float) -> void:
 if main.player.active and not ended:
  elapsed+=delta;notification_time=maxf(0,notification_time-delta)
  if flags.get('exit_authorized',false) and main.player.position.z < -43:finish(true)
 main.update_hud()
func objective() -> String:
 if ended:return ''
 if inventory.count('surgery_order')==0:return 'Read the preparation order in the surgical prep room.'
 if inventory.count('surgical_card')==0:return 'Recover the sterile badge from surgical reception.'
 if not flags.get('vent',false):return 'Prime ventilation in Operating Theatre A.'
 if not flags.get('equipment',false):return 'Start perfusion in Operating Theatre B.'
 if not flags.get('power',false):return 'Read the electrical schedule and restore the circuit.'
 if inventory.count('sterile_key')==0:return 'Use the sterile badge to search restricted medical storage.'
 if inventory.count('surgery_trial')==0:return 'Recover the Project Midnight surgical trial record.'
 return 'Release the stairwell isolation controller, open the north door and cross the threshold.'
func apply_power() -> void:
 main.hospital.get_node('Lighting/ExitSign').visible=flags.get('power',false)
func restore_chapter_flags() -> void:configure_doors()
func allowed_flags() -> Array:return ['storage_authorized','vent','equipment','circuit_B','circuit_A','circuit_C','power','exit_authorized','enemy_introduced']
func progress_signature() -> String:return JSON.stringify(flags)
func valid_save_position(value: Variant) -> bool:
 if not value is Array or value.size()!=3:return false
 for v in value:
  if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(v)):return false
 return value[0]>=-9 and value[0]<=9 and value[1]>=0 and value[1]<=3 and value[2]>=-44 and value[2]<=12
func validate_chapter_flags(data: Dictionary) -> bool:
 for id in data.inventory:
  if id not in ['battery','medkit'] and EXTRA.definition(id).get('chapter',0)!=2:return false
 if data.flags.get('storage_authorized',false) and (not data.inventory.has('surgery_order') or not data.inventory.has('surgical_card')):return false
 if data.flags.get('equipment',false) and not data.flags.get('vent',false):return false
 if data.flags.get('enemy_introduced',false) and not data.flags.get('equipment',false):return false
 if data.flags.get('power',false) and not (data.flags.get('circuit_B',false) and data.flags.get('circuit_A',false) and data.flags.get('circuit_C',false)):return false
 if data.flags.get('exit_authorized',false) and (not data.flags.get('power',false) or not data.inventory.has('sterile_key') or not data.inventory.has('surgery_trial')):return false
 return true
func document_total() -> int:return 3
