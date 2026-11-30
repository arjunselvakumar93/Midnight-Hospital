extends RefCounted
## Puzzles and mandatory items are identical in every profile.
const PROFILES = {
	"Story":{"detection":0.55,"damage":18.0,"hearing":0.75,"drain":0.55,"chase":3.5},
	"Normal":{"detection":1.0,"damage":32.0,"hearing":1.0,"drain":1.0,"chase":4.2},
	"Nightmare":{"detection":1.35,"damage":44.0,"hearing":1.2,"drain":1.4,"chase":4.5}}
static func apply(game: Node, id: String) -> void:
	var data: Dictionary=PROFILES.get(id,PROFILES.Normal)
	game.enemy.detection_sensitivity=data.detection
	game.enemy.attack_damage=data.damage
	if game.enemy.has_method("apply_difficulty_hearing"):
		game.enemy.apply_difficulty_hearing(data.hearing)
	else:
		game.enemy.hearing_multiplier=data.hearing
	game.enemy.chase_speed=data.chase
	game.main.player.battery_drain_multiplier=data.drain
static func supplies(game: Node, id: String) -> void:
	if id=="Story":
		game.inventory.add("battery"); game.inventory.add("medkit")
	elif id=="Nightmare":
		var seen: Dictionary={}
		for item in game.objects:
			if item.item_id in ["battery","medkit"]:
				if seen.has(item.item_id):
					item.taken=true
					if item.kind in ["drawer","cabinet"]:
						item.get_node("Contents").hide()
					else:
						item.hide(); item.collision_layer=0
				seen[item.item_id]=true
