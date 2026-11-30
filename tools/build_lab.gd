extends SceneTree
func _initialize() -> void:call_deferred("build")
func set_owners(node:Node,root_node:Node) -> void:
	for child in node.get_children():child.owner=root_node;set_owners(child,root_node)
func build() -> void:
	var root_node=Node3D.new();root_node.name="Chapter4"
	load("res://scripts/campaign/lab_builder.gd").new().build(root_node);set_owners(root_node,root_node)
	var scene=PackedScene.new();var packed=scene.pack(root_node)
	if packed!=OK:push_error("Could not pack the Laboratory chapter scene.");quit(packed);return
	var result=ResourceSaver.save(scene,"res://scenes/chapters/chapter_4.tscn")
	root_node.free();print("Laboratory chapter scene saved: ",result);quit(result)
