extends Node
## Closed opaque doors hide room furniture only; physics, clues and AI stay live.
const ROOMS={"PatientRoom101":"Patient101","PatientRoom102":"Patient102","PatientRoom103":"Patient103","NurseStation":"Nursestation","SecurityOffice":"Securityoffice","UtilityAndStorage":"Utilitystorage"}
var main: Node
var enabled := true
var rooms: Dictionary={}
func _ready() -> void:
 var mapping: Dictionary=main.hospital.get_meta("room_doors",ROOMS)
 for id in mapping:
  rooms[id]=main.hospital.get_node("Furniture/"+id)
  rooms[id].set_meta("portal_door",mapping[id])
 update_visibility()
func _process(_delta: float) -> void:
 update_visibility()
func update_visibility() -> void:
 for id in rooms:
  var room: Node3D=rooms[id]
  var door: Node3D=main.session.get_door(str(room.get_meta("portal_door")))
  var offset: Vector3=main.player.global_position-room.global_position
  var inside := absf(offset.x)<3.7 and absf(offset.z)<5.0
  room.visible=not enabled or inside or absf(door.target_angle)>0.001 or absf(door.leaf.rotation.y)>0.001
 for draw in main.mvp.batches.batches:
  var id: String=draw.get_meta('room','')
  draw.visible=main.mvp.batches.enabled and (not rooms.has(id) or rooms[id].visible)
func _exit_tree() -> void:
 for room in rooms.values():
  if is_instance_valid(room): room.show()
