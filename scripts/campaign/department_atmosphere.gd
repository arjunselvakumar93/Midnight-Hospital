extends Node3D
var game: Node
var silhouette: Node3D
var remaining:=0.0
var duration:=3.5
var affected: Light3D
var original:=0.0
var pulse: OmniLight3D
func _ready() -> void:
 silhouette=preload('res://scripts/enemy/patient_model.gd').new();add_child(silhouette);silhouette.hide()
 pulse=OmniLight3D.new();pulse.light_color=Color(.3,.8,.7);pulse.omni_range=3;pulse.light_energy=0;pulse.shadow_enabled=false;add_child(pulse)
func present(id: String) -> void:
 reset_visuals();remaining=duration
 if id=='doorway_silhouette' and not game.director.reduced_intensity:
  silhouette.global_position=game.main.player.position-game.main.player.camera.global_basis.z*4
  silhouette.rotation.y=game.main.player.rotation.y+PI;silhouette.show()
 elif id=='monitor_awakes':pulse.global_position=game.main.player.position+Vector3.UP*2
 elif id in ['room_light_out','corridor_flicker'] and not game.main.player.reduced_flashing:
  for light in game.main.hospital.get_node('Lighting').get_children():
   if light is OmniLight3D and light.position.distance_to(game.main.player.position)<6:affected=light;original=light.light_energy;break
func _process(delta: float) -> void:
 if remaining<=0 or not game.main.player.active:return
 remaining=maxf(0,remaining-delta)
 var envelope=sin(PI*(duration-remaining)/duration)
 if is_instance_valid(affected):affected.light_energy=original*(1-envelope*.55)
 pulse.light_energy=envelope*.45
 if remaining<=0:reset_visuals()
func reset_visuals() -> void:
 if is_instance_valid(affected):affected.light_energy=original
 affected=null
 if is_instance_valid(silhouette):silhouette.hide()
 if is_instance_valid(pulse):pulse.light_energy=0
 remaining=0

func reset() -> void:reset_visuals()
