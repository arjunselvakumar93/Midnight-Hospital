extends Node3D
## Cell-local instancing keeps light bounds/culling local; collision bodies stay intact.
var originals: Array[MeshInstance3D] = []
var batches: Array[MultiMeshInstance3D] = []
var enabled := true
var source_count := 0
func build(furniture: Node3D) -> void:
	var groups: Dictionary={}
	for node in furniture.find_children("*","MeshInstance3D",true,false):
		if not node.is_visible_in_tree() or not node.mesh is BoxMesh: continue
		var material: Material=node.material_override
		if not material: continue
		var at: Vector3=node.global_position
		var room=node
		while room.get_parent()!=furniture: room=room.get_parent()
		var key := str(room.name)+":"+str(material.get_rid())+":"+str(node.mesh.size)+":"+str(Vector2i(floori(at.x/4),floori(at.z/4)))
		if not groups.has(key): groups[key]=[]
		groups[key].append(node)
	for key in groups:
		var nodes: Array=groups[key]
		if nodes.size()<3: continue
		var mesh := MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=nodes[0].mesh
		mesh.instance_count=nodes.size()
		var draw := MultiMeshInstance3D.new()
		draw.multimesh=mesh
		draw.material_override=nodes[0].material_override
		var room=nodes[0]
		while room.get_parent()!=furniture: room=room.get_parent()
		draw.set_meta("room",str(room.name))
		add_child(draw)
		for i in range(nodes.size()):
			var original: MeshInstance3D=nodes[i]
			var transform: Transform3D=global_transform.affine_inverse()*original.global_transform
			mesh.set_instance_transform(i,transform)
			original.hide(); originals.append(original)
		batches.append(draw)
	source_count=originals.size()
func set_enabled(value: bool) -> void:
	enabled=value
	for original in originals: original.visible=not value
	for batch in batches: batch.visible=value
