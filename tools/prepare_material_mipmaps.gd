extends SceneTree
## Offline preparation; retain full-resolution originals and add lower mip levels.
func _initialize() -> void:
 for file in DirAccess.get_files_at('res://materials'):
  if not file.ends_with('.res'): continue
  var path='res://materials/'+file
  var material=load(path) as StandardMaterial3D
  if not material: continue
  for property in ['albedo_texture','roughness_texture','normal_texture']:
   var texture=material.get(property) as Texture2D
   if not texture: continue
   var image=texture.get_image()
   if not image or image.has_mipmaps(): continue
   if property=='albedo_texture' and material.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR: continue
   var result=image.generate_mipmaps(property=='normal_texture')
   if result!=OK: push_error('Mip preparation failed: '+path); quit(1); return
   material.set(property,ImageTexture.create_from_image(image))
  material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  if ResourceSaver.save(material,path)!=OK: push_error('Cannot save '+path); quit(1); return
  print('Prepared mipmaps: ',file)
 quit()
