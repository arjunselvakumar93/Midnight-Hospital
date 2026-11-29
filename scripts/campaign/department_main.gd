extends 'res://scripts/main.gd'
func make_session() -> Node:
 return preload('res://scripts/campaign/department_session.gd').new()
