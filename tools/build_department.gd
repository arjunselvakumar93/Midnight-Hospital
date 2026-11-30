extends SceneTree
func _initialize() -> void:call_deferred('build')
func own(node: Node,root: Node) -> void:
 for child in node.get_children():
  child.owner=root
  own(child,root)
func build() -> void:
 var root_node=Node3D.new();root_node.name='Chapter2'
 load('res://scripts/campaign/department_builder.gd').new().build(root_node)
 own(root_node,root_node)
 var scene=PackedScene.new();scene.pack(root_node)
 var result=ResourceSaver.save(scene,'res://scenes/chapters/chapter_2.tscn')
 root_node.free();print('Surgery scene saved: ',result);quit(result)
