extends SceneTree
var checks:=0
var failures:=0
func check(value: bool, label: String) -> void:
 checks+=1
 if value: print('PASS: ',label)
 else: failures+=1; push_error('FAIL: '+label)
func _initialize() -> void:
 call_deferred('run')
func run() -> void:
 var main=load('res://scenes/main.tscn').instantiate(); root.add_child(main); current_scene=main
 await process_frame; await physics_frame
 var run=main.mvp
 var visibility=run.visibility
 var room: Node3D=visibility.rooms.PatientRoom101
 var door=main.session.get_door('Patient101')
 main.player.position=Vector3(0,0.1,8); visibility.update_visibility()
 check(not room.visible,'Closed opaque room hides only its furniture outside')
 var masked=run.batches.batches.filter(func(draw):return draw.get_meta('room','')=='PatientRoom101')
 check(not masked.is_empty() and masked.all(func(draw):return not draw.visible),'Room batches follow portal visibility')
 var body=room.find_children('*','StaticBody3D',true,false)[0]
 var collision: CollisionShape3D=body.find_child('*',true,false) as CollisionShape3D
 check(body.is_inside_tree() and body.collision_layer!=0 and (not collision or not collision.disabled),'Hidden furniture keeps its physics body enabled')
 main.player.position=room.global_position+Vector3(0,0.1,0); visibility.update_visibility()
 check(room.visible and masked.all(func(draw):return draw.visible),'Inside room remains rendered even with a closed door')
 main.player.position=Vector3.ZERO; door.target_angle=-PI/2; visibility.update_visibility()
 check(room.visible,'Opening target reveals furniture before door movement')
 door.target_angle=0; door.leaf.rotation.y=-0.02; visibility.update_visibility()
 check(room.visible,'Moving closing door retains room presentation')
 door.leaf.rotation.y=0; visibility.update_visibility()
 check(not room.visible,'Furniture hides only after door fully closes')
 visibility.enabled=false; visibility.update_visibility()
 check(visibility.rooms.values().all(func(node):return node.visible),'Comparison switch restores every room')
 visibility.enabled=true
 var all_mips:=true; var all_filters:=true
 for file in DirAccess.get_files_at('res://materials'):
  if not file.ends_with('.res'):continue
  var mat=load('res://materials/'+file) as StandardMaterial3D
  if mat.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED: all_mips=all_mips and mat.albedo_texture.get_image().has_mipmaps()
  all_filters=all_filters and mat.texture_filter==BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 check(all_mips,'Opaque authored surfaces carry offline mipmaps')
 check(all_filters,'Shared palette uses mip-aware filtering')
 var senses=main.session.enemy.detection_sensitivity; var polygons=main.session.navigation.polygon_total
 for quality in ['Low','Medium','High']:run.quality=quality;run.apply_quality()
 check(main.session.enemy.detection_sensitivity==senses and main.session.navigation.polygon_total==polygons and run.normal_defaults.keys().all(func(mat):return mat.normal_enabled==run.normal_defaults[mat]),'Graphics presets preserve enemy senses and navigation')
 run.quality='Low';run.apply_quality()
 check(main.menu.visible and not main.player.flashlight.shadow_enabled and main.player.reduced_flashing,'Low applies before gameplay and preserves comfort')
 print('Phase 6.1: ',checks,' checks; ',failures,' failures')
 main.queue_free();await create_timer(0.15).timeout
 quit(1 if failures else 0)
