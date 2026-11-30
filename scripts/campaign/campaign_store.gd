extends RefCounted
## Separate versioned campaign records; original checkpoint keys are never erased.
const VERSION=2
const Store=preload('res://scripts/platform/persistent_store.gd')
var path := 'user://campaign_v2.json'
var key := 'campaign-v2'
var error := ''
func fresh(difficulty: String='Normal') -> Dictionary:
 return {'version':VERSION,'current':1,'unlocked':[1],'difficulty':difficulty,'completed':{},'checkpoints':{},'evidence':[],'decisions':{},'endings':[],'health':100.0,'battery':100.0,'supplies':{}}
func valid(data: Variant) -> bool:
 if not data is Dictionary:return false
 if typeof(data.get('version')) not in [TYPE_INT,TYPE_FLOAT] or data.version!=VERSION:return false
 if data.get('difficulty') not in ['Story','Normal','Nightmare']:return false
 for name in ['completed','checkpoints','decisions','supplies']:
  if not data.get(name) is Dictionary:return false
 for name in ['unlocked','evidence','endings']:
  if not data.get(name) is Array:return false
 if data.unlocked.is_empty() or data.unlocked.size()>5:return false
 for i in range(data.unlocked.size()):
  if typeof(data.unlocked[i]) not in [TYPE_INT,TYPE_FLOAT] or data.unlocked[i]!=i+1:return false
 if typeof(data.get('current')) not in [TYPE_INT,TYPE_FLOAT] or data.current not in data.unlocked:return false
 for name in ['health','battery']:
  var v: Variant=data.get(name)
  if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(v)) or v<0 or v>100:return false
 for id in data.checkpoints:
  if str(id) not in ['1','2','3','4','5'] or not data.checkpoints[id] is Dictionary:return false
  var snapshot: Dictionary=data.checkpoints[id]
  if typeof(snapshot.get('version')) not in [TYPE_INT,TYPE_FLOAT] or snapshot.version!=1 or snapshot.get('difficulty')!=data.difficulty:return false
 for id in data.completed:
  if str(id) not in ['1','2','3','4','5'] or not data.completed[id] is Dictionary:return false
  for field in ['seconds','documents','scares','damage']:
   var value: Variant=data.completed[id].get(field)
   if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)) or value<0 or value>1000000:return false
 for id in data.supplies:
  if id not in ['battery','medkit'] or typeof(data.supplies[id]) not in [TYPE_INT,TYPE_FLOAT] or data.supplies[id]<0 or data.supplies[id]>99 or data.supplies[id]!=floorf(data.supplies[id]):return false
 for list in [data.evidence,data.endings]:
  if list.size()>100:return false
  for id in list:
   if not id is String or id.length()>80 or list.count(id)!=1:return false
 for id in data.decisions:
  if id not in ['research','evacuation'] or data.decisions[id] not in ['destroy','expose','leave','route','contain']:return false
 return true
func encode(data: Dictionary) -> String:
 var payload=JSON.stringify(data)
 return JSON.stringify({'version':VERSION,'payload':payload,'sha256':payload.sha256_text()})
func decode(text: String) -> Dictionary:
 if text.is_empty() or text.length()>131072:return {}
 var parser=JSON.new()
 if parser.parse(text)!=OK or not parser.data is Dictionary:return {}
 var outer: Dictionary=parser.data
 if typeof(outer.get('version')) not in [TYPE_INT,TYPE_FLOAT] or outer.version!=VERSION or not outer.get('payload') is String or outer.get('sha256')!=outer.payload.sha256_text():return {}
 if parser.parse(outer.payload)!=OK or not valid(parser.data):return {}
 return parser.data
func read_text(suffix: String='') -> String:
 if OS.has_feature('web'):return Store.read(key+suffix)
 if not FileAccess.file_exists(path+suffix):return ''
 var file=FileAccess.open(path+suffix,FileAccess.READ)
 return file.get_as_text() if file and file.get_length()<=131072 else ''
func load_state() -> Dictionary:
 var data=decode(read_text())
 return decode(read_text('-backup' if OS.has_feature('web') else '.bak')) if data.is_empty() else data
func save(data: Dictionary) -> bool:
 error=''
 if not valid(data):error='Campaign data is invalid; previous save retained.';return false
 var text=encode(data)
 var previous=read_text()
 if OS.has_feature('web'):
  if not decode(previous).is_empty() and not Store.write(key+'-backup',previous):error='Campaign storage unavailable; progress remains in this session.';return false
  if not Store.write(key,text):error='Campaign storage unavailable; progress remains in this session.';return false
  return true
 var file=FileAccess.open(path+'.tmp',FileAccess.WRITE)
 if not file:error='Campaign storage unavailable; progress remains in this session.';return false
 file.store_string(text);file.flush();file.close()
 if decode(read_text('.tmp')).is_empty():error='Campaign write verification failed.';return false
 var absolute=ProjectSettings.globalize_path(path)
 if not decode(previous).is_empty():
  if FileAccess.file_exists(path+'.bak'):DirAccess.remove_absolute(absolute+'.bak')
  if DirAccess.rename_absolute(absolute,absolute+'.bak')!=OK:error='Campaign backup failed.';return false
 elif FileAccess.file_exists(path):
  if DirAccess.remove_absolute(absolute)!=OK:error='Cannot replace damaged campaign save.';return false
 if DirAccess.rename_absolute(absolute+'.tmp',absolute)!=OK:error='Campaign write failed; backup retained.';return false
 return true
