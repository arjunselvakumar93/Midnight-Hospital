extends 'res://scripts/horror/director.gd'
func events() -> Array:
 return [
 {'id':'surgical_monitor','presentation':'monitor_awakes','caption':'[Recovery monitor] A pulse, without a patient.','zone':'patient','once':true,'weight':3,'major':false},
 {'id':'sterile_knock','presentation':'locked_knocking','caption':'[Three measured taps behind the sterile door]','zone':'corridor','once':true,'weight':2,'major':false},
 {'id':'theatre_shadow','presentation':'doorway_silhouette','caption':'[A figure stands beneath the surgical lamp]','zone':'patient','once':true,'weight':1,'major':true,'flag':'equipment'},
 {'id':'surgical_lamp_dip','presentation':'room_light_out','caption':'[The lamp fades; the room remains navigable]','zone':'any','once':true,'weight':2,'major':false}]
func make_visuals() -> Node3D:
 return preload('res://scripts/campaign/department_atmosphere.gd').new()
